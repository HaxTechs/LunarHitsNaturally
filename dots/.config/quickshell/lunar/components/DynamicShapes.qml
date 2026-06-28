import QtQuick

/*
    IDEA!!!
    ExpandingShape
    ──────────────
    A small shape — round, pill, square, whatever radius you give it — that
    morphs smoothly into a bigger "popup" shape on click, and back down
    again. Two independent content slots let the collapsed and expanded
    states be completely different things.

    QUICK USAGE
    -----------
    import "../../components"   

    ExpandingShape {
        id: myShape
        collapsedWidth: 32;  collapsedHeight: 32;  collapsedRadius: 16
        expandedWidth: 280;  expandedHeight: 180;  expandedRadius: 20
        shapeColor: "#7c83fd"

        collapsedContent: Component { Text { text: "hi"; anchors.centerIn: parent } }
        content:          Component { Text { text: "expanded!"; anchors.centerIn: parent } }
    }

    Closing is left to the host (your bar / window background), e.g.:
        MouseArea { anchors.fill: parent; onClicked: myShape.close() }

    See README.md and modules/shapeshowcase/ for full worked examples
    (clock, quick-settings panel, notification list, action grid) and for
    how to make several shapes close each other automatically.

    WHY STATES/TRANSITIONS INSTEAD OF A SIMPLE Behavior
    -----------------------------------------------------
    Open and close use different easing (bounce on open, clean on close).
    A Behavior with `easing.type: expanded ? A : B` looks reasonable but is
    a race condition — the property being animated and the easing binding
    both depend on `expanded` at the same instant, and QML doesn't guarantee
    they update in the same tick. The symptom is the *previous* click's
    easing showing up on the *current* click. States/Transitions match
    `from`/`to` explicitly, so direction is structural, not inferred.
*/
Item {
    id: root

    // ---------- Collapsed state ----------
    property real collapsedWidth: 32
    property real collapsedHeight: 32
    property real collapsedRadius: collapsedHeight / 2
    property real collapsedContentMargins: 4

    // ---------- Expanded (popup) state ----------
    property real expandedWidth: 320
    property real expandedHeight: 220
    property real expandedRadius: 20
    property real expandedContentMargins: 18

    property color shapeColor: "#5865f2"
    property bool expanded: false

    // Gap between the shape's collapsed position and where its top edge
    // sits once expanded. 0 = flush against the bar, no gap.
    property real dropGap: 0

    // Content slots. Each takes a Component — put whatever you want in here.
    property alias content: contentLoader.sourceComponent
    property alias collapsedContent: collapsedLoader.sourceComponent

    // Animation tuning — safe to override per-instance.
    property int animationDuration: 420
    property int openEasing: Easing.OutBack    // bounce on launch
    property int closeEasing: Easing.OutCubic  // clean, no overshoot, on close
    property real bounceOvershoot: 1.4         // higher = snappier bounce

    property alias currentRadius: shapeBg.radius

    signal opened()
    signal closed()

    function open()   { expanded = true }
    function close()  { expanded = false }
    function toggle() { expanded = !expanded }

    onExpandedChanged: expanded ? opened() : closed()

    z: expanded ? 100 : 1 // float above neighbors while popped up

    state: expanded ? "expanded" : "collapsed"

    states: [
        State {
            name: "collapsed"
            PropertyChanges { target: root; width: root.collapsedWidth; height: root.collapsedHeight }
            PropertyChanges { target: root; anchors.topMargin: 0 }
            PropertyChanges { target: shapeBg; radius: root.collapsedRadius }
        },
        State {
            name: "expanded"
            PropertyChanges { target: root; width: root.expandedWidth; height: root.expandedHeight }
            PropertyChanges { target: root; anchors.topMargin: root.dropGap }
            PropertyChanges { target: shapeBg; radius: root.expandedRadius }
        }
    ]

    transitions: [
        Transition {
            from: "collapsed"; to: "expanded"
            NumberAnimation {
                target: root; properties: "width,height"
                duration: root.animationDuration
                easing.type: root.openEasing
                easing.overshoot: root.bounceOvershoot
            }
            NumberAnimation {
                target: root; property: "anchors.topMargin"
                duration: root.animationDuration
                easing.type: root.openEasing
                easing.overshoot: root.bounceOvershoot
            }
            NumberAnimation {
                target: shapeBg; property: "radius"
                duration: root.animationDuration
                easing.type: root.openEasing
                easing.overshoot: root.bounceOvershoot
            }
        },
        Transition {
            from: "expanded"; to: "collapsed"
            NumberAnimation {
                target: root; properties: "width,height"
                duration: root.animationDuration
                easing.type: root.closeEasing
            }
            NumberAnimation {
                target: root; property: "anchors.topMargin"
                duration: root.animationDuration
                easing.type: root.closeEasing
            }
            NumberAnimation {
                target: shapeBg; property: "radius"
                duration: root.animationDuration
                easing.type: root.closeEasing
            }
        }
    ]

    Rectangle {
        id: shapeBg
        anchors.fill: parent
        color: root.shapeColor
        radius: root.collapsedRadius // initial value; the State machine takes over

        // Only toggles open while collapsed. Once expanded, this no longer
        // swallows clicks: interactive content (sliders, switches, buttons)
        // behaves normally, and clicking "dead" space inside the popup
        // falls through to whatever's behind it — typically your bar's
        // background MouseArea, which should call close() on the open shape.
        MouseArea {
            anchors.fill: parent
            enabled: !root.expanded
            onClicked: root.toggle()
        }

        Loader {
            id: collapsedLoader
            anchors.fill: parent
            anchors.margins: root.collapsedContentMargins
            active: !root.expanded
            opacity: root.expanded ? 0 : 1
            Behavior on opacity {
                NumberAnimation { duration: root.animationDuration * 0.6 }
            }
        }

        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.margins: root.expandedContentMargins
            active: root.expanded
            opacity: root.expanded ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: root.animationDuration * 0.6 }
            }
        }
    }
}
