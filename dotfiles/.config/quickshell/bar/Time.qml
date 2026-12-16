pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

    readonly property string timeString: Qt.formatDateTime(clock.date, "hh:mm AP")
    readonly property string dateString: Qt.formatDateTime(clock.date, "ddd MMM d")
    readonly property string fullString: Qt.formatDateTime(clock.date, "dddd, MMMM d, yyyy (hh:mm AP)")

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
}
