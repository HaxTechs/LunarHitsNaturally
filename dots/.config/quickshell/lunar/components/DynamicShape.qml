import QtQuick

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

    property string horizontalAnchor: "left"   
    property string verticalAnchor: "top"      

    property real anchorX: 0
    property real anchorY: 0

    property real gapOffset: 0

    x: {
        switch (horizontalAnchor) {
            case "center": return anchorX - width / 2
            case "right":  return anchorX - width
            default:       return anchorX // "left"
        }
    }
    y: {
        var base
        switch (verticalAnchor) {
            case "center": base = anchorY - height / 2; break
            case "bottom": base = anchorY - height; break
            default:       base = anchorY // "top"
        }
        return base + gapOffset
    }

    property alias content: contentLoader.sourceComponent
    property alias collapsedContent: collapsedLoader.sourceComponent

    // Animation tuning  safe to override per-instance.
    property int animationDuration: 420
    property int openEasing: Easing.OutBack
    property int closeEasing: Easing.OutCubic  
    property real bounceOvershoot: 1.4         

    property alias currentRadius: shapeBg.radius


    implicitWidth: width
    implicitHeight: height

    property alias collapsedItem: collapsedLoader.item
    property alias expandedItem: contentLoader.item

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
            PropertyChanges { target: root; width: root.collapsedWidth; height: root.collapsedHeight; gapOffset: 0 }
            PropertyChanges { target: shapeBg; radius: root.collapsedRadius }
        },
        State {
            name: "expanded"
            PropertyChanges { target: root; width: root.expandedWidth; height: root.expandedHeight; gapOffset: root.dropGap }
            PropertyChanges { target: shapeBg; radius: root.expandedRadius }
        }
    ]

    transitions: [
        Transition {
            from: "collapsed"; to: "expanded"
            NumberAnimation {
                target: root; properties: "width,height,gapOffset"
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
                target: root; properties: "width,height,gapOffset"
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
        radius: root.collapsedRadius 

        // Only toggles open while collapsed. Once expanded, this no longer
        // swallows clicks: interactive content (sliders, switches, buttons)
        // behaves normally, and clicking "dead" space inside the popup
        // falls through to whatever's behind it, typically your bar's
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
