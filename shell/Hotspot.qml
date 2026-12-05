pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services

ColumnLayout {
    id: root

    readonly property string script: `${Quickshell.env("HOME")}/.local/bin/hotspot-toggle.sh`
    readonly property bool passwordValid: password.text.length >= 8 && password.text.length <= 63
    property bool on: false
    property string ssid

    function savePassword(): void {
        if (!passwordValid)
            return;
        Quickshell.execDetached([script, "password", password.text]);
        password.text = "";
    }

    width: 300
    spacing: Tokens.spacing.small

    StyledText {
        Layout.topMargin: Tokens.padding.medium
        text: "Hotspot"
        font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.medium

        StyledText {
            Layout.fillWidth: true
            text: "Enabled"
        }

        StyledSwitch {
            checked: root.on
            onToggled: Quickshell.execDetached([root.script])
        }
    }

    StyledText {
        text: root.ssid ? `Network: ${root.ssid}` : "Turn it on once to create the network"
        color: Colours.palette.m3onSurfaceVariant
        font: Tokens.font.body.small
    }

    StyledText {
        Layout.topMargin: Tokens.spacing.small
        text: "Settings"
        font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
    }

    StyledTextField {
        id: password

        Layout.fillWidth: true
        placeholderText: "New password"
        supportingText: "8 to 63 characters"
        echoMode: reveal.checked ? TextInput.Normal : TextInput.Password
        onAccepted: root.savePassword()
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.medium

        StyledText {
            Layout.fillWidth: true
            text: "Show password"
        }

        StyledSwitch {
            id: reveal
        }
    }

    TextButton {
        Layout.fillWidth: true
        Layout.minimumHeight: Tokens.font.body.medium.pointSize + Tokens.padding.medium * 2
        inactiveColour: Colours.palette.m3primary
        inactiveOnColour: Colours.palette.m3onPrimary
        text: "Save password"
        enabled: root.ssid && root.passwordValid
        onClicked: root.savePassword()
    }

    Process {
        id: activeCheck

        command: ["nmcli", "-t", "-f", "NAME", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: root.on = text.split("\n").includes("Hotspot")
        }
    }

    Process {
        id: ssidCheck

        command: ["nmcli", "-g", "802-11-wireless.ssid", "connection", "show", "Hotspot"]
        stdout: StdioCollector {
            onStreamFinished: root.ssid = text.trim()
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            activeCheck.running = true;
            ssidCheck.running = true;
        }
    }
}
