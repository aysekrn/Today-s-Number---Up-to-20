import QtQuick
import QtQuick.Controls
import QtQuick.Window // Ekran boyutlarını almak için eklendi

ApplicationWindow {
    id: mainWindow
    visible: true
    width: 800
    height: 800
    
    // UYGULAMAYI ROBOT EKRANININ TAM ORTASINA SABİTLEME KODU
    x: (Screen.width - width) / 2
    y: (Screen.height - height) / 2
    
    title: "Sayı Oyunları"
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint

    // ── Ana Yuvarlak Çerçeve ───────────────────────────────────────
    Rectangle {
        id: bgCircle
        anchors.fill: parent
        radius: 400
        color: "#fff8e1"   // açık sarı arka plan
        clip: true
        border.color: "#f8bbd0"  // açık pembe kenarlık
        border.width: 8

        // ── Ana StackView ──────────────────────────────────────────
        StackView {
            id: stackView
            anchors.fill: parent
            initialItem: "MenuScreen.qml"

            pushEnter: Transition {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 220 }
            }
            pushExit: Transition {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 180 }
            }
            popEnter: Transition {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 220 }
            }
            popExit: Transition {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 180 }
            }
        }

        // ── Kapatma Butonu (Sadece Menüde Görünür) ─────────────────
        Rectangle {
            width: 44
            height: 44
            radius: 22
            color: "#f48fb1"
            border.color: "#e91e63"
            border.width: 2
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: 138
            anchors.rightMargin: 138
            z: 20
            
            visible: stackView.depth === 1 

            Text {
                anchors.centerIn: parent
                text: "✕"
                font.pixelSize: 20
                font.bold: true
                color: "white"
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Qt.quit() 
                hoverEnabled: true
                onEntered: parent.color = "#e91e63"
                onExited:  parent.color = "#f48fb1"
            }
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }

    // ── Controller sinyalleri → ekran geçişleri ────────────────────
    Connections {
        target: gameController

        function onShowMenuScreen() {
            stackView.pop(null)
        }

        function onShowBeeScreen() {
            if (stackView.depth > 1) {
                stackView.pop(null)
            }
            stackView.push("BeeGameScreen.qml")
        }

        function onShowTenFrameScreen() {
            stackView.push("TenFrameScreen.qml")
        }

        function onShowHoneycombScreen() {
            stackView.push("HoneycombGameScreen.qml")
        }

        function onShowCardScreen() {
            stackView.push("CardGameScreen.qml") 
        }
    }
}