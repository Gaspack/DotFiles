
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io

PanelWindow {
    id: root
    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 300
    color: "#20232e"

    Column {
        anchors {
            centerIn: parent
            margins: 10
        }
        spacing: 12
        width: parent.width - 20

        Text {
            text: "PowerShell on Linux"
            color: "white"
            font.pixelSize: 22
        }

        Button {
            text: "Show Theme"
            width: parent.width

            onClicked: {
                systemInfoText.text = "Loading theme..."
                // Execute command and store in /tmp
                runInfo.running = true
            }
        }

        ScrollView {
            width: parent.width
            height: 200
            clip: true

            Text {
                id: systemInfoText
                text: "Click button to load..."
                color: "#8be9fd"
                wrapMode: Text.Wrap
                padding: 5
            }
        }
    }

    // Execute PowerShell, write JSON, extract theme
    Process {
        id: runInfo
        command: ["bash", "-c", "pwsh -NoProfile -Command \"@{ Theme = (Get-OmarchyThemeCurrent) } | ConvertTo-Json\" > /tmp/theme_output.txt 2>&1 && grep -oP '\"Theme\"\\s*:\\s*\"\\K[^\"]*' /tmp/theme_output.txt > /tmp/theme_value.txt 2>&1"]

        onExited: {
            console.log("Command executed with exit code:", exitCode)
            readTimer.start()
        }
    }

    Timer {
        id: readTimer
        interval: 300
        running: false
        repeat: false

        onTriggered: {
            displayTheme()
        }
    }

    function displayTheme() {
        // Read theme value
        let themeProcess = Qt.createQmlObject('import Quickshell.Io; Process {}', root)
        themeProcess.command = ["bash", "-c", "cat /tmp/theme_value.txt 2>/dev/null || echo 'unknown'"]
        
        themeProcess.onExited.connect(function() {
            // Read JSON output
            let jsonProcess = Qt.createQmlObject('import Quickshell.Io; Process {}', root)
            jsonProcess.command = ["bash", "-c", "cat /tmp/theme_output.txt 2>/dev/null || echo '{}'"]
            
            jsonProcess.onExited.connect(function() {
                // Update display with both values
                let theme = themeProcess.stdout.toString().trim() || "unknown"
                let json = jsonProcess.stdout.toString().trim() || "{}"
                
                systemInfoText.text = "✓ Omarchy Theme Configuration\n" +
                    "━━━━━━━━━━━━━━━━━\n\n" +
                    "Theme: " + theme + "\n\n" +
                    "JSON Output:\n" +
                    json
                
                jsonProcess.destroy()
            })
            jsonProcess.running = true
            themeProcess.destroy()
        })
        themeProcess.running = true
    }
}
