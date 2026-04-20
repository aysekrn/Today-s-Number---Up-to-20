import QtQuick
import QtQuick.Controls

Item {
    id: beeGameScreen

    ListModel { id: beeModel }

    Component.onCompleted: {
        beeModel.clear()
    }

    Timer {
        id: nextGameTimer
        interval: 2000
        running: gameModel.isWinner
        repeat: false
        onTriggered: {
            gameController.proceedToTenFrame()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 400
        color: "#FCF6E8"
        border.color: "transparent"
        border.width: 0
        clip: true
    }

    Rectangle {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 110
        width: 450
        height: 90
        color: "#FFFDE7"
        radius: 15
        border.color: "#FFCA28"
        border.width: 3
        z: 10

        Rectangle {
            id: closeBtn
            width: 36; height: 36; radius: 18
            color: "#f48fb1"
            border.color: "#e91e63"
            border.width: 2
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 10

            Text { text: "✕"; anchors.centerIn: parent; color: "white"; font.pixelSize: 18; font.bold: true }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: gameController.returnToMenu()
                onEntered: closeBtn.scale = 1.1; onExited: closeBtn.scale = 1.0; hoverEnabled: true
            }
            Behavior on scale { NumberAnimation { duration: 100 } }
        }

        Text {
            id: instructionLabel
            text: gameModel.isWinner ? "Harika! Doğru bildiniz 🎉" : gameModel.instructionText
            font.pixelSize: 22
            font.bold: true
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            width: parent.width - 90
            color: "#5e35b1"
            anchors.centerIn: parent
        }
    }

    // ── Çiçek: assetDir context property ile dinamik yol ──────────────
    Image {
        id: flowerImage
        source: assetDir + "/flower.png"
        width: 640; height: 640
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: 30
        anchors.verticalCenterOffset: 40
        fillMode: Image.PreserveAspectFit

        Item {
            id: beeContainer
            anchors.fill: parent

            Repeater {
                model: beeModel

                Image {
                    id: singleBee
                    source: assetDir + "/bee.png"
                    width: 80; height: 80
                    fillMode: Image.PreserveAspectFit
                    x: model.bX !== undefined ? model.bX : 100
                    y: model.bY !== undefined ? model.bY : 100
                    scale: 0

                    Component.onCompleted: popAnim.start()
                    NumberAnimation on scale {
                        id: popAnim
                        from: 0; to: 1; duration: 400; easing.type: Easing.OutBack
                    }

                    SequentialAnimation {
                        id: flyAwayAnim
                        NumberAnimation {
                            target: singleBee; property: "x"
                            to: flowerImage.width + 200; duration: 400; easing.type: Easing.InBack
                        }
                        ScriptAction {
                            script: {
                                gameController.removeBee()
                                beeModel.remove(index)
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !gameModel.isWinner && !flyAwayAnim.running
                        onClicked: flyAwayAnim.start()
                    }
                }
            }
        }
    }

    // ── Kovan: assetDir context property ile dinamik yol ─────────────
    Image {
        id: hiveImage
        source: assetDir + "/hive.png"
        width: 160; height: 160
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 35
        anchors.left: parent.left
        anchors.leftMargin: 18
        fillMode: Image.PreserveAspectFit

        MouseArea {
            anchors.fill: parent
            enabled: !gameModel.isWinner
            onClicked: {
                if (beeModel.count >= 22) {
                    gameModel.instructionText = "Kovan boşaldı!"
                    return
                }
                var ex = [], ey = []
                for (var i = 0; i < beeModel.count; ++i) {
                    ex.push(beeModel.get(i).bX)
                    ey.push(beeModel.get(i).bY)
                }
                var pos = gameController.calculateNewBeePosition(ex, ey)
                beeModel.append({"bX": pos[0], "bY": pos[1]})
                gameController.addBee()
                hiveAnim.start()
            }
        }

        SequentialAnimation {
            id: hiveAnim
            NumberAnimation { target: hiveImage; property: "scale"; to: 1.18; duration: 140; easing.type: Easing.OutQuad }
            NumberAnimation { target: hiveImage; property: "scale"; to: 1.0;  duration: 140; easing.type: Easing.InQuad }
        }
    }

    Button {
        id: checkBtn
        text: "Kontrol Et!"
        font.pixelSize: 22
        font.bold: true
        width: 155; height: 50
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 50
        visible: !gameModel.isWinner

        background: Rectangle {
            radius: 25
            color: checkBtn.pressed ? "#29b6f6" : "#4fc3f7"
            border.color: "#039be5"; border.width: 3
        }
        contentItem: Text {
            text: parent.text; color: "white"; font: parent.font
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        onClicked: gameController.checkBees()
    }
}
