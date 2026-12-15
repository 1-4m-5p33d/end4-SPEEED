import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.sidebarRight.calendar
import qs.services
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

PopupWindow {
    id: root
    required property Item anchorItem
    readonly property bool verticalBar: Config.options.bar.vertical
    readonly property bool barAtBottom: Config.options.bar.bottom
    property date currentMonth: new Date(new Date().getFullYear(), new Date().getMonth(), 1)
    property date selectedDate: new Date()
    readonly property date firstDate: {
        const first = root.currentMonth;
        return new Date(first.getFullYear(), first.getMonth(), 1 - (first.getDay() + 6) % 7);
    }
    readonly property date lastDate: new Date(firstDate.getFullYear(), firstDate.getMonth(), firstDate.getDate() + 41)
    property var events: []
    property string eventError: ""
    property bool loading: false
    readonly property var dayEvents: events.filter(event => event.date === dateKey(selectedDate))

    function dateKey(value) {
        return `${value.getFullYear()}-${String(value.getMonth() + 1).padStart(2, "0")}-${String(value.getDate()).padStart(2, "0")}`;
    }

    function showToday() {
        selectedDate = new Date();
        currentMonth = new Date(selectedDate.getFullYear(), selectedDate.getMonth(), 1);
    }

    function moveMonth(amount) {
        currentMonth = new Date(currentMonth.getFullYear(), currentMonth.getMonth() + amount, 1);
        selectedDate = new Date(currentMonth.getFullYear(), currentMonth.getMonth(), 1);
    }

    function refreshEvents() {
        if (!visible) return;
        eventProcess.running = false;
        events = [];
        eventError = "";
        loading = true;
        eventProcess.command = ["python3", `${Directories.scriptPath}/calendar/akonadi-events.py`, dateKey(firstDate), dateKey(lastDate)];
        eventProcess.running = true;
    }

    visible: false
    color: "transparent"
    implicitWidth: popupBackground.implicitWidth + Appearance.sizes.elevationMargin * 2
    implicitHeight: popupBackground.implicitHeight + Appearance.sizes.elevationMargin * 2
    anchor {
        item: root.anchorItem
        edges: root.verticalBar ? (root.barAtBottom ? Edges.Left : Edges.Right) : (root.barAtBottom ? Edges.Top : Edges.Bottom)
        gravity: root.verticalBar ? (root.barAtBottom ? Edges.Left : Edges.Right) : (root.barAtBottom ? Edges.Top : Edges.Bottom)
        adjustment: PopupAdjustment.SlideX | PopupAdjustment.SlideY
    }

    onVisibleChanged: {
        if (visible) {
            const monthBeforeOpening = dateKey(currentMonth);
            showToday();
            if (dateKey(currentMonth) === monthBeforeOpening)
                refreshEvents();
        } else {
            eventProcess.running = false;
        }
    }
    onCurrentMonthChanged: refreshEvents()

    HyprlandFocusGrab {
        active: root.visible
        windows: [root]
        onCleared: root.visible = false
    }
    Timer {
        interval: 120000
        running: root.visible
        repeat: true
        onTriggered: root.refreshEvents()
    }
    Process {
        id: eventProcess
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const response = JSON.parse(text);
                    root.events = response.events || [];
                    root.eventError = response.error || "";
                } catch (error) {
                    root.eventError = Translation.tr("Could not read calendar events");
                }
                root.loading = false;
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 && root.loading) {
                root.eventError = Translation.tr("Could not read calendar events");
                root.loading = false;
            }
        }
    }

    StyledRectangularShadow { target: popupBackground }
    Rectangle {
        id: popupBackground
        anchors.centerIn: parent
        implicitWidth: content.implicitWidth + 20
        implicitHeight: content.implicitHeight + 20
        color: Appearance.m3colors.m3surfaceContainer
        radius: Appearance.rounding.small
        border.width: 1
        border.color: Appearance.colors.colLayer0Border

        ColumnLayout {
            id: content
            anchors.centerIn: parent
            spacing: 8
            implicitWidth: 306

            StyledPopupHeaderRow {
                icon: "calendar_month"
                label: Qt.locale().toString(root.selectedDate, "dddd, MMMM d, yyyy")
            }
            RowLayout {
                Layout.fillWidth: true
                CalendarHeaderButton {
                    buttonText: Qt.locale().toString(root.currentMonth, "MMMM yyyy")
                    tooltipText: Translation.tr("Jump to current month")
                    downAction: () => root.showToday()
                }
                Item { Layout.fillWidth: true }
                CalendarHeaderButton {
                    forceCircle: true
                    downAction: () => root.moveMonth(-1)
                    contentItem: MaterialSymbol { text: "chevron_left"; iconSize: Appearance.font.pixelSize.larger }
                }
                CalendarHeaderButton {
                    forceCircle: true
                    downAction: () => root.moveMonth(1)
                    contentItem: MaterialSymbol { text: "chevron_right"; iconSize: Appearance.font.pixelSize.larger }
                }
            }
            GridLayout {
                Layout.alignment: Qt.AlignHCenter
                columns: 7
                rowSpacing: 3
                columnSpacing: 4
                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                    delegate: StyledText {
                        required property string modelData
                        Layout.preferredWidth: 38
                        horizontalAlignment: Text.AlignHCenter
                        text: Translation.tr(modelData)
                        color: Appearance.colors.colOnSurfaceVariant
                        font.weight: Font.DemiBold
                    }
                }
                Repeater {
                    model: 42
                    delegate: RippleButton {
                        id: dayButton
                        required property int index
                        readonly property date dayDate: new Date(root.firstDate.getFullYear(), root.firstDate.getMonth(), root.firstDate.getDate() + index)
                        readonly property string dayKey: root.dateKey(dayDate)
                        readonly property bool inMonth: dayDate.getMonth() === root.currentMonth.getMonth()
                        readonly property bool isToday: dayKey === root.dateKey(DateTime.clock.date)
                        implicitWidth: 38
                        implicitHeight: 38
                        buttonRadius: Appearance.rounding.full
                        toggled: dayKey === root.dateKey(root.selectedDate)
                        downAction: () => {
                            root.selectedDate = dayDate;
                            if (!inMonth)
                                root.currentMonth = new Date(dayDate.getFullYear(), dayDate.getMonth(), 1);
                        }
                        contentItem: Item {
                            StyledText {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.verticalCenterOffset: root.events.some(event => event.date === dayButton.dayKey) ? -3 : 0
                                text: dayButton.dayDate.getDate()
                                color: dayButton.toggled ? Appearance.m3colors.m3onPrimary :
                                    dayButton.inMonth ? Appearance.colors.colOnLayer1 : Appearance.colors.colOutlineVariant
                                font.weight: dayButton.isToday ? Font.DemiBold : Font.Normal
                            }
                            Rectangle {
                                visible: root.events.some(event => event.date === dayButton.dayKey)
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 5
                                width: 4; height: 4; radius: 2
                                color: dayButton.toggled ? Appearance.m3colors.m3onPrimary : Appearance.colors.colPrimary
                            }
                        }
                    }
                }
            }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Appearance.colors.colLayer0Border }
            StyledText {
                text: Qt.locale().toString(root.selectedDate, "dddd, MMMM d")
                font.weight: Font.DemiBold
                color: Appearance.colors.colOnSurfaceVariant
            }
            StyledText {
                visible: root.loading || root.eventError.length > 0 || root.dayEvents.length === 0
                text: root.loading ? Translation.tr("Loading events…") :
                    root.eventError.length > 0 ? root.eventError : Translation.tr("No events")
                color: Appearance.colors.colOnSurfaceVariant
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            Flickable {
                visible: root.dayEvents.length > 0 && !root.loading && root.eventError.length === 0
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(eventColumn.implicitHeight, 140)
                contentHeight: eventColumn.implicitHeight
                clip: true
                ColumnLayout {
                    id: eventColumn
                    width: parent.width
                    spacing: 5
                    Repeater {
                        model: root.dayEvents
                        delegate: RowLayout {
                            id: eventRow
                            required property var modelData
                            Layout.fillWidth: true
                            StyledText {
                                text: eventRow.modelData.time || Translation.tr("All day")
                                color: Appearance.colors.colOnSurfaceVariant
                                font.pixelSize: Appearance.font.pixelSize.small
                            }
                            StyledText {
                                Layout.fillWidth: true
                                text: eventRow.modelData.title
                                elide: Text.ElideRight
                                color: Appearance.colors.colOnLayer1
                            }
                        }
                    }
                }
            }
            CalendarHeaderButton {
                Layout.alignment: Qt.AlignRight
                buttonText: Translation.tr("Open Merkuro")
                downAction: () => {
                    Quickshell.execDetached(["merkuro-calendar"]);
                    root.visible = false;
                }
            }
        }
    }
}
