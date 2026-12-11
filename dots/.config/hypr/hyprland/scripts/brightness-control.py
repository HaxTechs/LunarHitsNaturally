#!/usr/bin/env python3
import sys
import os
import subprocess
import json
import re
import concurrent.futures

CACHE_DIR = "/tmp/lunar-brightness"
os.makedirs(CACHE_DIR, exist_ok=True)
DEVICES_CACHE = os.path.join(CACHE_DIR, "devices.json")

def has_internal_backlight():
    bl_dir = "/sys/class/backlight"
    return os.path.isdir(bl_dir) and len(os.listdir(bl_dir)) > 0

def detect_ddc_monitors():
    monitors = []
    try:
        out = subprocess.check_output(
            ["ddcutil", "detect", "--terse"],
            text=True, stderr=subprocess.DEVNULL, timeout=5
        )
        current = {}
        for line in out.splitlines():
            line = line.strip()
            if line.startswith("Display "):
                if current and "name" in current and "bus" in current:
                    monitors.append(current)
                current = {"display": int(line.split()[1])}
            elif line.startswith("I2C bus:"):
                m = re.search(r"/dev/i2c-(\d+)", line)
                if m:
                    current["bus"] = int(m.group(1))
            elif line.startswith("DRM connector:"):
                conn = line.split(":", 1)[1].strip()
                current["name"] = re.sub(r"^card\d+-", "", conn)
            elif line.startswith("Monitor:"):
                current["model"] = line.split(":", 1)[1].strip()
        if current and "name" in current and "bus" in current:
            monitors.append(current)
    except Exception:
        pass
    return monitors

def get_devices(force_refresh=False):
    if not force_refresh and os.path.isfile(DEVICES_CACHE):
        try:
            with open(DEVICES_CACHE, "r") as f:
                return json.load(f)
        except Exception:
            pass
    devices = {
        "has_backlight": has_internal_backlight(),
        "monitors": detect_ddc_monitors()
    }
    try:
        with open(DEVICES_CACHE, "w") as f:
            json.dump(devices, f)
    except Exception:
        pass
    return devices

def get_focused_monitor():
    try:
        out = subprocess.check_output(["hyprctl", "monitors", "-j"], text=True, stderr=subprocess.DEVNULL, timeout=2)
        monitors = json.loads(out)
        for m in monitors:
            if m.get("focused"):
                return m.get("name")
    except Exception:
        pass
    return None

def get_val_cache(name):
    cf = os.path.join(CACHE_DIR, f"val_{name}")
    if os.path.isfile(cf):
        try:
            with open(cf, "r") as f:
                return int(f.read().strip())
        except Exception:
            pass
    return None

def set_val_cache(name, val):
    cf = os.path.join(CACHE_DIR, f"val_{name}")
    try:
        with open(cf, "w") as f:
            f.write(str(int(val)))
    except Exception:
        pass

def read_monitor_brightness(bus, name=None, use_cache=True):
    if use_cache and name:
        cached = get_val_cache(name)
        if cached is not None:
            return cached
    try:
        out = subprocess.check_output(
            ["ddcutil", "--bus", str(bus), "getvcp", "10", "--terse", "--sleep-multiplier", "0"],
            text=True, stderr=subprocess.DEVNULL, timeout=3
        )
        parts = out.strip().split()
        if len(parts) >= 5 and parts[0] == "VCP" and parts[1] == "10":
            val = int(parts[3])
            if name:
                set_val_cache(name, val)
            return val
    except Exception:
        pass
    return 50

def read_backlight_brightness():
    try:
        out = subprocess.check_output(["brightnessctl", "--machine-readable"], text=True, stderr=subprocess.DEVNULL, timeout=2)
        for line in out.strip().splitlines():
            parts = line.split(",")
            if len(parts) >= 4 and parts[1] == "backlight":
                cur = float(parts[2])
                max_v = float(parts[3])
                return int(round((cur / max_v) * 100))
    except Exception:
        pass
    return 50

def write_monitor_brightness(bus, val, name=None):
    val = max(1, min(100, int(val)))
    if name:
        set_val_cache(name, val)
    try:
        subprocess.run(
            ["ddcutil", "--bus", str(bus), "setvcp", "10", str(val), "--sleep-multiplier", "0"],
            check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=4
        )
        return True
    except Exception:
        return False

def write_backlight_brightness(val):
    val = max(1, min(100, int(val)))
    set_val_cache("backlight", val)
    try:
        subprocess.run(["brightnessctl", "set", f"{val}%", "--quiet"], check=True, timeout=2)
        return True
    except Exception:
        return False

def cmd_detect():
    devs = get_devices(force_refresh=True)
    monitors_data = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as ex:
        futures = {}
        for m in devs.get("monitors", []):
            futures[m["name"]] = ex.submit(read_monitor_brightness, m["bus"], m["name"], False)
        for m in devs.get("monitors", []):
            val = futures[m["name"]].result()
            monitors_data.append({
                "name": m["name"],
                "bus": m["bus"],
                "model": m.get("model", ""),
                "brightness": val
            })

    bl_val = None
    if devs.get("has_backlight"):
        bl_val = read_backlight_brightness()
        set_val_cache("backlight", bl_val)

    focused = get_focused_monitor()
    primary_val = 50
    if focused:
        for md in monitors_data:
            if md["name"] == focused:
                primary_val = md["brightness"]
                break
    elif monitors_data:
        primary_val = monitors_data[0]["brightness"]
    elif bl_val is not None:
        primary_val = bl_val

    result = {
        "available": bool(devs.get("has_backlight") or monitors_data),
        "has_backlight": devs.get("has_backlight", False),
        "focused": focused,
        "primary_brightness": primary_val,
        "monitors": monitors_data
    }
    print(json.dumps(result))

def cmd_get(target=None):
    devs = get_devices(force_refresh=False)
    focused = get_focused_monitor()
    target = target or focused

    if devs.get("has_backlight") and (target == "backlight" or not devs.get("monitors")):
        val = read_backlight_brightness()
        print(json.dumps({"target": "backlight", "brightness": val, "monitors": []}))
        return

    monitors_data = []
    found_val = None
    for m in devs.get("monitors", []):
        val = read_monitor_brightness(m["bus"], m["name"], True)
        monitors_data.append({"name": m["name"], "brightness": val, "bus": m["bus"], "model": m.get("model", "")})
        if m["name"] == target:
            found_val = val

    if found_val is None and monitors_data:
        found_val = monitors_data[0]["brightness"]

    print(json.dumps({
        "target": target or "all",
        "brightness": found_val if found_val is not None else 50,
        "monitors": monitors_data
    }))

def cmd_set(val, target=None):
    val = max(1, min(100, int(val)))
    devs = get_devices(force_refresh=False)
    target = (target or "").strip()

    if devs.get("has_backlight") and (target == "backlight" or target == "all" or not devs.get("monitors")):
        write_backlight_brightness(val)

    monitors = devs.get("monitors", [])
    if target == "all" or not target:
        with concurrent.futures.ThreadPoolExecutor(max_workers=4) as ex:
            for m in monitors:
                ex.submit(write_monitor_brightness, m["bus"], val, m["name"])
    else:
        for m in monitors:
            if m["name"] == target:
                write_monitor_brightness(m["bus"], val, m["name"])
                break
    try:
        subprocess.Popen(["qs", "-c", "lunar", "ipc", "call", "lunar.osd", "brightness", str(val), str(target or "")], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        pass
    print(json.dumps({"success": True, "value": val, "target": target or "all"}))

def cmd_step(delta, target=None):
    devs = get_devices(force_refresh=False)
    focused = get_focused_monitor()
    target = target or focused
    cur = 50

    if devs.get("has_backlight") and (target == "backlight" or not devs.get("monitors")):
        cur = read_backlight_brightness()
    else:
        for m in devs.get("monitors", []):
            if not target or target == "all" or m["name"] == target:
                cur = read_monitor_brightness(m["bus"], m["name"], True)
                break

    new_val = max(1, min(100, cur + delta))
    cmd_set(new_val, target)

if __name__ == "__main__":
    action = sys.argv[1] if len(sys.argv) > 1 else "get"
    if action == "detect":
        cmd_detect()
    elif action == "get":
        tgt = sys.argv[2] if len(sys.argv) > 2 else None
        cmd_get(tgt)
    elif action == "set":
        v = int(sys.argv[2]) if len(sys.argv) > 2 else 50
        tgt = sys.argv[3] if len(sys.argv) > 3 else None
        cmd_set(v, tgt)
    elif action == "up":
        step = int(sys.argv[2]) if len(sys.argv) > 2 else 5
        tgt = sys.argv[3] if len(sys.argv) > 3 else None
        cmd_step(step, tgt)
    elif action == "down":
        step = int(sys.argv[2]) if len(sys.argv) > 2 else 5
        tgt = sys.argv[3] if len(sys.argv) > 3 else None
        cmd_step(-step, tgt)
    else:
        print(f"Unknown command: {action}", file=sys.stderr)
        sys.exit(1)
