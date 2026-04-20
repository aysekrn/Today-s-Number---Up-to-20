import QtQuick
import QtQuick.Controls

Item {
    id: honeycombScreen

    // ── Otomatik Geçiş Zamanlayıcısı (Kart Oyununa Geçer) ──
    Timer {
        id: nextGameTimer
        interval: 2000 // 2 saniye bekle
        repeat: false
        onTriggered: {
            gameController.proceedToCardGame()
        }
    }

    // ── Arka Plan ──────────────────────────────────────────────────
    Rectangle {
        anchors.fill: parent
        radius: 400
        color: "#FCF6E8" 
        clip: true
        border.color: "transparent" 
        border.width: 0

        // =========================================================
        // ÇİÇEKLER VE ARILAR
        // =========================================================

        Item {
            id: flowerTL; width: 130; height: 130; x: 60; y: 250; z: 10
            Image { anchors.centerIn: parent; source: assetDir + "/small_flower.png"; width: 130; height: 130; fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true }
            Image { id: tlBee1; source: assetDir + "/bee.png"; width: 45; height: 45; x: 30; y: 30; z: 2; smooth: true; mipmap: true; Behavior on opacity { NumberAnimation { duration: 300 } } }
            Image { id: tlBee2; source: assetDir + "/bee.png"; width: 45; height: 45; x: 58; y: 58; z: 2; smooth: true; mipmap: true; Behavior on opacity { NumberAnimation { duration: 300 } } }
            property int availableBees: 2
            function sendBee() {
                if (availableBees === 2) { tlBee2.opacity = 0; availableBees = 1; }
                else if (availableBees === 1) { tlBee1.opacity = 0; availableBees = 0; }
            }
            function resetBees() { tlBee1.opacity = 1; tlBee2.opacity = 1; availableBees = 2; }
        }

        Item {
            id: flowerTR; width: 130; height: 130; x: 610; y: 250; z: 10
            Image { anchors.centerIn: parent; source: assetDir + "/small_flower.png"; width: 130; height: 130; fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true }
            Image { id: trBee1; source: assetDir + "/bee.png"; width: 45; height: 45; x: 30; y: 30; z: 2; smooth: true; mipmap: true; Behavior on opacity { NumberAnimation { duration: 300 } } }
            Image { id: trBee2; source: assetDir + "/bee.png"; width: 45; height: 45; x: 58; y: 58; z: 2; smooth: true; mipmap: true; Behavior on opacity { NumberAnimation { duration: 300 } } }
            property int availableBees: 2
            function sendBee() {
                if (availableBees === 2) { trBee2.opacity = 0; availableBees = 1; }
                else if (availableBees === 1) { trBee1.opacity = 0; availableBees = 0; }
            }
            function resetBees() { trBee1.opacity = 1; trBee2.opacity = 1; availableBees = 2; }
        }

        Item {
            id: flowerBL; width: 130; height: 130; x: 100; y: 550; z: 10
            Image { anchors.centerIn: parent; source: assetDir + "/small_flower.png"; width: 130; height: 130; fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true }
            Image { id: blBee1; source: assetDir + "/bee.png"; width: 45; height: 45; x: 30; y: 30; z: 2; smooth: true; mipmap: true; Behavior on opacity { NumberAnimation { duration: 300 } } }
            Image { id: blBee2; source: assetDir + "/bee.png"; width: 45; height: 45; x: 58; y: 58; z: 2; smooth: true; mipmap: true; Behavior on opacity { NumberAnimation { duration: 300 } } }
            property int availableBees: 2
            function sendBee() {
                if (availableBees === 2) { blBee2.opacity = 0; availableBees = 1; }
                else if (availableBees === 1) { blBee1.opacity = 0; availableBees = 0; }
            }
            function resetBees() { blBee1.opacity = 1; blBee2.opacity = 1; availableBees = 2; }
        }

        Item {
            id: flowerBR; width: 130; height: 130; x: 570; y: 550; z: 10
            Image { anchors.centerIn: parent; source: assetDir + "/small_flower.png"; width: 130; height: 130; fillMode: Image.PreserveAspectFit; smooth: true; mipmap: true }
            Image { id: brBee1; source: assetDir + "/bee.png"; width: 45; height: 45; x: 30; y: 30; z: 2; smooth: true; mipmap: true; Behavior on opacity { NumberAnimation { duration: 300 } } }
            Image { id: brBee2; source: assetDir + "/bee.png"; width: 45; height: 45; x: 58; y: 58; z: 2; smooth: true; mipmap: true; Behavior on opacity { NumberAnimation { duration: 300 } } }
            property int availableBees: 2
            function sendBee() {
                if (availableBees === 2) { brBee2.opacity = 0; availableBees = 1; }
                else if (availableBees === 1) { brBee1.opacity = 0; availableBees = 0; }
            }
            function resetBees() { brBee1.opacity = 1; brBee2.opacity = 1; availableBees = 2; }
        }

        // --- BAŞLIK ---
        Rectangle {
            id: titleFrame
            width: titleColumn.implicitWidth + 40
            height: titleColumn.implicitHeight + 40
            color: "#FFFDE7" 
            border.color: "#FFCA28" 
            border.width: 3; radius: 15; z: 50
            x: 164; y: 111

            Column {
                id: titleColumn
                anchors.centerIn: parent
                spacing: 10

                Text {
                    id: titleMain
                    text: "Bugünün Sayısı: " + gameModel.targetNumber
                    font.pixelSize: 42; color: "#5e35b1"; font.bold: true 
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text {
                    id: titleSub
                    text: "Hadi " + gameModel.targetNumber + " rakamlarını bulalım!"
                    font.pixelSize: 32; color: "#e91e63"; font.bold: true 
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }

        // --- PETEK OYUN ALANI ---
        Item {
            id: gameArea
            width: 900; height: 600; z: 5
            x: -43; y: 145

            property var cellPositions: [
                {x: 80,  y: 165}, {x: 80,  y: 223}, {x: 136, y: 133}, {x: 136, y: 195},
                {x: 134, y: 253}, {x: 188, y: 102}, {x: 188, y: 163}, {x: 189, y: 224},
                {x: 188, y: 283}, {x: 244, y: 134}, {x: 297, y: 105}, {x: 299, y: 166},
                {x: 242, y: 194}, {x: 241, y: 253}, {x: 297, y: 225}, {x: 297, y: 285},
                {x: 352, y: 253}, {x: 351, y: 197}, {x: 353, y: 135}, {x: 408, y: 105},
                {x: 407, y: 166}, {x: 409, y: 224}, {x: 406, y: 285}, {x: 464, y: 133},
                {x: 462, y: 195}, {x: 463, y: 256}, {x: 518, y: 164}, {x: 518, y: 225}
            ]

            Image {
                id: mainHoneycombImage
                source: assetDir + "/honeycomb.png"
                width: 600; fillMode: Image.PreserveAspectFit; anchors.centerIn: parent
                smooth: true; mipmap: true

                Repeater {
                    id: honeycombRepeater
                    model: gameModel.honeycombNumbersList

                    Item {
                        id: cellItem
                        x: (gameArea.cellPositions[index] ? gameArea.cellPositions[index].x : 0) - (width / 2)
                        y: (gameArea.cellPositions[index] ? gameArea.cellPositions[index].y : 0) - (height / 2)
                        width: 50; height: 50

                        property bool isSolved: false
                        property bool isBeeLanded: false

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.pixelSize: 36; color: "black"; font.bold: true // Rakamlar siyah
                            opacity: cellItem.isBeeLanded ? 0.0 : 1.0
                            Behavior on opacity { NumberAnimation { duration: 300 } }
                        }

                        Image {
                            anchors.centerIn: parent
                            source: assetDir + "/bee.png"
                            width: 45; height: 45
                            fillMode: Image.PreserveAspectFit
                            smooth: true; mipmap: true
                            opacity: cellItem.isBeeLanded ? 1.0 : 0.0
                            Behavior on opacity { NumberAnimation { duration: 300 } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: !parent.isSolved
                            onClicked: gameController.checkHoneycombCell(index, modelData)
                        }

                        SequentialAnimation on x {
                            id: shakeAnim
                            running: false
                            NumberAnimation { from: cellItem.x; to: cellItem.x - 5; duration: 50 }
                            NumberAnimation { to: cellItem.x + 5; duration: 50 }
                            NumberAnimation { to: cellItem.x - 5; duration: 50 }
                            NumberAnimation { to: cellItem.x; duration: 50 }
                        }

                        function shake() { shakeAnim.start() }
                        function setSolved() { isSolved = true }
                        function landBee() { isBeeLanded = true }
                        function resetCell() { isSolved = false; isBeeLanded = false }
                    }
                }
            }
        }

        // =========================================================
        // ARI HAVUZU (Uçan Arılar - Yeni Kavisli Animasyon)
        // =========================================================
        property int currentBeeIndex: 0

        Repeater {
            id: flyingBeesPool
            model: 10

            Item {
                id: poolBee
                width: 70; height: 70; z: 1000
                x: -200; y: -200
                visible: false

                property var targetCell: null
                property real wingAngle: 0

                Image {
                    anchors.fill: parent
                    source: assetDir + "/bee.png"
                    fillMode: Image.PreserveAspectFit
                    smooth: true; mipmap: true
                    rotation: poolBee.wingAngle
                }

                // Kanat titremesi
                SequentialAnimation {
                    id: wingAnim
                    running: false
                    loops: Animation.Infinite
                    NumberAnimation { target: poolBee; property: "wingAngle"; to: 14;  duration: 70 }
                    NumberAnimation { target: poolBee; property: "wingAngle"; to: -14; duration: 70 }
                    NumberAnimation { target: poolBee; property: "wingAngle"; to: 0;   duration: 55 }
                }

                // Kavisli cubic bezier yol
                PathAnimation {
                    id: flyAnim
                    target: poolBee
                    duration: 950
                    easing.type: Easing.InOutSine

                    path: Path {
                        id: flightPath
                        startX: 0; startY: 0
                        PathCubic {
                            id: pathCubic
                            control1X: 0; control1Y: 0
                            control2X: 0; control2Y: 0
                            x: 0; y: 0
                        }
                    }

                    onStarted: {
                        poolBee.visible  = true
                        wingAnim.running = true
                    }
                    onFinished: {
                        wingAnim.running  = false
                        wingAnim.stop()
                        poolBee.wingAngle = 0
                        poolBee.visible   = false
                        poolBee.x = -200; poolBee.y = -200
                        if (targetCell) targetCell.landBee()
                    }
                }

                function startFlight(startX, startY, targetX, targetY, cellRef) {
                    targetCell = cellRef
                    flyAnim.stop()

                    // Cubic bezier kavis hesabı
                    var cx   = (startX + targetX) / 2
                    var cy   = (startY + targetY) / 2
                    var dx   = targetX - startX
                    var dy   = targetY - startY
                    var dist = Math.sqrt(dx * dx + dy * dy) || 1
                    var nx   = -dy / dist
                    var ny   =  dx / dist
                    var bow  = dist * 0.42
                    var cp1X = cx + nx * bow - dx * 0.18
                    var cp1Y = cy + ny * bow - dy * 0.18
                    var cp2X = cx + nx * bow * 0.45 + dx * 0.18
                    var cp2Y = cy + ny * bow * 0.45 + dy * 0.18

                    flightPath.startX   = startX + 35
                    flightPath.startY   = startY + 35
                    pathCubic.control1X = cp1X + 35
                    pathCubic.control1Y = cp1Y + 35
                    pathCubic.control2X = cp2X + 35
                    pathCubic.control2Y = cp2Y + 35
                    pathCubic.x         = targetX + 35
                    pathCubic.y         = targetY + 35

                    poolBee.x = startX
                    poolBee.y = startY
                    flyAnim.start()
                }
            }
        }

    } // Rectangle sonu

    // =========================================================
    // PYTHON BAĞLANTILARI
    // =========================================================
    Connections {
        target: gameController

        function onHoneycombCorrectClicked(index, flowerIndex) {
            var cell = honeycombRepeater.itemAt(index)
            if (!cell) return

            cell.setSolved()

            var cellGlobalPos = cell.mapToItem(honeycombScreen, 0, 0)

            var flowers = [flowerTL, flowerTR, flowerBL, flowerBR]
            var sourceFlower = flowers[flowerIndex % 4]
            sourceFlower.sendBee()

            var startX = sourceFlower.x + (sourceFlower.width  / 2) - 35
            var startY = sourceFlower.y + (sourceFlower.height / 2) - 35

            var endX = cellGlobalPos.x + (cell.width  / 2) - 35
            var endY = cellGlobalPos.y + (cell.height / 2) - 35

            var beeIdx = (honeycombScreen.children[0].currentBeeIndex) % flyingBeesPool.count
            honeycombScreen.children[0].currentBeeIndex++
            var activeBee = flyingBeesPool.itemAt(beeIdx)
            if (activeBee) {
                activeBee.startFlight(startX, startY, endX, endY, cell)
            }
        }

        function onHoneycombWrongClicked(index) {
            var cell = honeycombRepeater.itemAt(index)
            if (cell) cell.shake()
        }

        function onHoneycombGameWon() {
            titleMain.text = "Tebrikler! 🐝"
            titleSub.text  = "Bütün Arılar Yerleşti!"
            nextGameTimer.start() // YENİ: 2 Saniyelik zamanlayıcı başlar
        }

        function onHoneycombNumbersListChanged() {
            nextGameTimer.stop() // Yeniden başladığında timer'ı sıfırla
            
            honeycombScreen.children[0].currentBeeIndex = 0
            flowerTL.resetBees(); flowerTR.resetBees()
            flowerBL.resetBees(); flowerBR.resetBees()

            for (var i = 0; i < honeycombRepeater.count; i++) {
                var cell = honeycombRepeater.itemAt(i)
                if (cell) cell.resetCell()
            }

            titleMain.text = "Bugünün Sayısı: " + gameModel.targetNumber
            titleSub.text  = "Hadi " + gameModel.targetNumber + " rakamlarını bulalım!"
        }
    }
}