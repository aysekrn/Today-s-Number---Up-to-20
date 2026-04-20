import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: menuScreen

    property int selectedNumber: 1

    Rectangle {
        anchors.fill: parent
        radius: 400
        color: "#FCF6E8" // Tatlı krem arka plan
        border.color: "transparent"
        border.width: 0
        clip: true

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 18

            // ── Başlık ─────────────────────────────────────────────
            Text {
                text: "Bugünün Numarası"
                font.pixelSize: 42
                font.bold: true
                color: "#5e35b1" // Mor yazı
                Layout.alignment: Qt.AlignHCenter
                style: Text.Outline
                styleColor: "#ffffff"
            }

            // ── Sol kart + Sağ grid ────────────────────────────────
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 24

                // Sol: Büyük sayı kartı (Sarı pastel)
                Rectangle {
                    width: 200
                    height: 280
                    radius: 20
                    color: "#FFFDE7" // Çerçeveye uygun pastel sarı iç dolgu
                    border.color: "#FFCA28"
                    border.width: 3

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 16

                        Text {
                            text: "Bugünün\nNumarası:"
                            font.pixelSize: 18
                            color: "#5e35b1"
                            horizontalAlignment: Text.AlignHCenter
                            Layout.alignment: Qt.AlignHCenter
                            font.bold: true
                        }

                        Text {
                            text: selectedNumber.toString()
                            font.pixelSize: 90
                            font.bold: true
                            color: "#e91e63"
                            style: Text.Outline
                            styleColor: "#f8bbd0"
                            Layout.alignment: Qt.AlignHCenter
                        }

                        // Mavi Başla Butonu
                        Rectangle {
                            width: 130
                            height: 46
                            radius: 23
                            color: "#4fc3f7"
                            border.color: "#29b6f6"
                            border.width: 3
                            Layout.alignment: Qt.AlignHCenter

                            Text {
                                anchors.centerIn: parent
                                text: "► Başla"
                                font.pixelSize: 20
                                font.bold: true
                                color: "white"
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: parent.color = "#29b6f6"
                                onExited:  parent.color = "#4fc3f7"
                                onPressed: parent.scale = 0.92
                                onReleased: parent.scale = 1.0
                                onClicked: gameController.startGame(selectedNumber)
                            }
                            Behavior on scale { NumberAnimation { duration: 80 } }
                            Behavior on color  { ColorAnimation  { duration: 120 } }
                        }
                    }
                }

                // Sağ: Sayı seçim ızgarası (Pembe pastel)
                Rectangle {
                    width: 340
                    height: 280
                    radius: 20
                    color: "#FCE4EC" // Çerçeveye uygun pastel pembe iç dolgu
                    border.color: "#F48FB1"
                    border.width: 3

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 10

                        Text {
                            text: "Ya da Numaranızı Seçin"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#5e35b1"
                            Layout.alignment: Qt.AlignHCenter
                        }

                        GridLayout {
                            columns: 5
                            rowSpacing: 8
                            columnSpacing: 8
                            Layout.alignment: Qt.AlignHCenter

                            Repeater {
                                model: 20

                                Rectangle {
                                    id: numBtn
                                    width: 52
                                    height: 52
                                    radius: 10
                                    color: selectedNumber === (index + 1) ? "#f06292" : "#ffffff"
                                    border.color: selectedNumber === (index + 1) ? "#e91e63" : "#ffd54f"
                                    border.width: selectedNumber === (index + 1) ? 3 : 2

                                    Text {
                                        anchors.centerIn: parent
                                        text: (index + 1).toString()
                                        font.pixelSize: 22
                                        font.bold: true
                                        color: selectedNumber === (index + 1) ? "white" : "#d81b60"
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onEntered: if (selectedNumber !== index + 1) numBtn.color = "#fff59d"
                                        onExited:  numBtn.color = selectedNumber === (index + 1) ? "#f06292" : "#ffffff"
                                        onPressed: numBtn.scale = 0.88
                                        onReleased: numBtn.scale = 1.0
                                        onClicked: selectedNumber = index + 1
                                    }
                                    Behavior on scale { NumberAnimation { duration: 90 } }
                                    Behavior on color  { ColorAnimation  { duration: 100 } }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}