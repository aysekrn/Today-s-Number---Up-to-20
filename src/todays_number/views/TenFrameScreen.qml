import QtQuick
import QtQuick.Controls
import QtMultimedia

Item {
    id: tenFrameScreen

    // Hedef sayı 10'dan büyükse veya 10'dan fazla boncuk konduysa ikinci tahtayı göster
    property bool needsSecondBoard: gameModel.targetNumber > 10 || gameModel.currentCount > 10

    // Ses efektleri
    SoundEffect { id: correctSound; source: assetDir + "/correct.wav"; volume: 1.0 }
    SoundEffect { id: wrongSound;   source: assetDir + "/wrong.wav";   volume: 0.7 }

    // ── Otomatik Geçiş Zamanlayıcısı ─────────────────
    Timer {
        id: nextGameTimer
        interval: 2000 // 2 saniye (2000 milisaniye)
        repeat: false
        onTriggered: {
            gameController.proceedToHoneycomb()
        }
    }

    // ── Konfigürasyon ───────────────────────────────────────────────
    QtObject {
        id: cfg
        readonly property color bgColor:       "#FCF6E8"
        readonly property int   titleFontSize: 36
        readonly property color titleColor:    "#5e35b1"
        readonly property int   feedFontSize:  22
        readonly property color feedColor:     "#5e35b1"

        readonly property int spacingMain:      10
        readonly property int gapBelowTop:      5
        readonly property int gapBetweenBoards: needsSecondBoard ? 4 : 10 

        readonly property int   boardW:      560
        readonly property int   boardH:      needsSecondBoard ? 160 : 200
        readonly property color boardBg:     "#EAE5DF"
        readonly property color boardBg2:    "#D8D2CA"
        readonly property color boardBorder: "#BFB8AF"
        readonly property int   boardRadius: 22

        readonly property int beadSize: needsSecondBoard ? 50 : 64
        readonly property int slotSize: needsSecondBoard ? 54 : 68
        readonly property int cols:     5
        readonly property int rows:     2
        readonly property int padX:     18
        readonly property int padY:     12
        property  int cellW: (boardW - 2*padX) / cols
        property  int cellH: (boardH - 2*padY) / rows

        readonly property color slotColor:   "#C5BEB6"
        readonly property color slotBorder:  "#A8A09A"
        readonly property color beadOrange:  "#E8833A"
        readonly property color beadBorder:  "#B05818"
        readonly property color beadGreen:   "#4CAF64"
        readonly property color beadBorderG: "#1E6B33"
        
        readonly property color btnChkColor:  "#4fc3f7"
        readonly property color btnChkBorder: "#29b6f6"
    }

    // ── Arka plan rengi (daire şekli) ──────────────────────────────
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: cfg.bgColor
    }

    // ── İçerik Kolonu ──────────────────────────────────────────────
    Column {
        anchors.centerIn: parent
        spacing: cfg.spacingMain

        // ── Başlık Kutusu ve Çarpı Butonu ──
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: cfg.boardW
            height: titleColumn.implicitHeight + 30 // İçeriğe göre dinamik ve ferah yükseklik
            color: "#FFFDE7"
            opacity: 0.9
            radius: 15
            border.color: "#FFCA28"
            border.width: 2

            // Çarpı Butonu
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

            Column {
                id: titleColumn
                anchors.centerIn: parent
                spacing: 6
                Text {
                    text: "Bugünün sayısı: " + gameModel.targetNumber
                    font.pixelSize: cfg.titleFontSize 
                    font.bold: true
                    color: cfg.titleColor
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text {
                    text: gameModel.isCorrect ? "Harika! Doğru bildiniz 🎉" : gameModel.targetNumber + " tane boncuk yerleştirin"
                    font.pixelSize: cfg.feedFontSize
                    font.bold: true
                    color: gameModel.isCorrect ? "#43a047" : cfg.feedColor
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }

        Item { width: 1; height: cfg.gapBelowTop }

        // ── BİRİNCİ TAHTA ─────────────────────────────────────────
        Item {
            width: cfg.boardW; height: cfg.boardH
            anchors.horizontalCenter: parent.horizontalCenter

            Rectangle {
                width: parent.width; height: parent.height
                radius: cfg.boardRadius; color: "#000000"; opacity: 0.10; y: 6
            }
            
            Rectangle {
                id: board1
                anchors.fill: parent
                radius: cfg.boardRadius
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#FDFBF7" }
                    GradientStop { position: 0.3; color: cfg.boardBg }
                    GradientStop { position: 1.0; color: cfg.boardBg2 }
                }
                border.color: cfg.boardBorder; border.width: 2

                Rectangle {
                    x: cfg.padX * 0.5; y: parent.height / 2 - 1
                    width: parent.width - cfg.padX; height: 2
                    color: "#FFFFFF"; opacity: 0.7
                }

                Repeater {
                    model: 10
                    Item {
                        required property int index
                        property int  col: index % cfg.cols
                        property int  row: Math.floor(index / cfg.cols)
                        property real cx:  cfg.padX + col * cfg.cellW + cfg.cellW / 2
                        property real cy:  cfg.padY + row * cfg.cellH + cfg.cellH / 2

                        Rectangle {
                            x: parent.cx - cfg.slotSize / 2; y: parent.cy - cfg.slotSize / 2
                            width: cfg.slotSize; height: cfg.slotSize; radius: cfg.slotSize / 2
                            color: cfg.slotColor; border.color: cfg.slotBorder; border.width: 1.5
                        }

                        Rectangle {
                            id: bead1
                            x: parent.cx - cfg.beadSize / 2
                            y: parent.cy - cfg.beadSize / 2
                            width: cfg.beadSize; height: cfg.beadSize; radius: cfg.beadSize / 2
                            visible: index < gameModel.currentCount

                            color: (gameModel.currentCount, gameController.getBeadColor(index)) === "green"
                                   ? cfg.beadGreen : cfg.beadOrange
                            border.color: (gameModel.currentCount, gameController.getBeadColor(index)) === "green"
                                          ? cfg.beadBorderG : cfg.beadBorder
                            border.width: 2

                            Rectangle {
                                x: parent.width * 0.18; y: parent.height * 0.10
                                width: parent.width * 0.45; height: parent.height * 0.30
                                radius: width / 2; color: "white"; opacity: 0.40; rotation: -20
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: !gameModel.isCorrect
                                onClicked: gameController.removeCounter()
                            }
                        }
                    }
                }
            }
        }

        Item { width: 1; height: cfg.gapBetweenBoards; visible: needsSecondBoard }

        // ── İKİNCİ TAHTA ──────────────────────────────────────────
        Item {
            width: cfg.boardW
            height: needsSecondBoard ? cfg.boardH : 0
            anchors.horizontalCenter: parent.horizontalCenter
            visible: needsSecondBoard

            Rectangle { 
                width: parent.width; height: parent.height; 
                radius: cfg.boardRadius; color: "#000000"; opacity: 0.10; y: 6 
            }
            
            Rectangle {
                id: board2
                anchors.fill: parent
                radius: cfg.boardRadius
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#F0EEEC" }
                    GradientStop { position: 1.0; color: "#CECAC6" }
                }
                border.color: "#B8B2AC"; border.width: 2

                Repeater {
                    model: 10
                    Item {
                        required property int index
                        property int  col: index % cfg.cols
                        property int  row: Math.floor(index / cfg.cols)
                        property real cx:  cfg.padX + col * cfg.cellW + cfg.cellW / 2
                        property real cy:  cfg.padY + row * cfg.cellH + cfg.cellH / 2

                        Rectangle {
                            x: parent.cx - cfg.slotSize / 2; y: parent.cy - cfg.slotSize / 2
                            width: cfg.slotSize; height: cfg.slotSize; radius: cfg.slotSize / 2
                            color: "#D2CECC"; border.color: "#909090"; border.width: 1.5
                        }

                        Rectangle {
                            id: bead2
                            x: parent.cx - cfg.beadSize / 2
                            y: parent.cy - cfg.beadSize / 2
                            width: cfg.beadSize; height: cfg.beadSize; radius: cfg.beadSize / 2
                            property int realIdx: index + 10
                            visible: realIdx < gameModel.currentCount

                            color: (gameModel.currentCount, gameController.getBeadColor(realIdx)) === "green"
                                   ? cfg.beadGreen : cfg.beadOrange
                            border.color: (gameModel.currentCount, gameController.getBeadColor(realIdx)) === "green"
                                          ? cfg.beadBorderG : cfg.beadBorder
                            border.width: 2

                            Rectangle {
                                x: parent.width * 0.18; y: parent.height * 0.10
                                width: parent.width * 0.45; height: parent.height * 0.30
                                radius: width / 2; color: "white"; opacity: 0.40; rotation: -20
                            }
                            MouseArea {
                                anchors.fill: parent
                                enabled: !gameModel.isCorrect
                                onClicked: gameController.removeCounter()
                            }
                        }
                    }
                }
            }
        }

        // ── ALT BUTONLAR (Normal Boyutlarda) ────────────────────
        Column {
            spacing: 12
            anchors.horizontalCenter: parent.horizontalCenter

            Text {
                text: "Silmek için boncuğa tıkla"
                color: cfg.feedColor; font.pixelSize: 16; font.bold: true 
                anchors.horizontalCenter: parent.horizontalCenter
                visible: !gameModel.isCorrect
            }

            // Oyun sırasındaki butonlar
            Row {
                spacing: 15
                anchors.horizontalCenter: parent.horizontalCenter
                visible: !gameModel.isCorrect // Doğru bilindiğinde gizlenir

                // +10 Butonu
                Button {
                    visible: needsSecondBoard
                    width: 150; height: 56 
                    background: Rectangle { color: cfg.btnChkColor; radius: 8; border.color: cfg.btnChkBorder; border.width: 2 }
                    contentItem: Item {
                        Row {
                            anchors.centerIn: parent; spacing: 10
                            Text { text: "+"; color: "#FFFFFF"; font.bold: true; font.pixelSize: 28; verticalAlignment: Text.AlignVCenter }
                            Rectangle {
                                width: 40; height: 40; radius: 20 
                                color: cfg.beadGreen; border.color: cfg.beadBorderG; border.width: 2
                                Rectangle {
                                    x: parent.width*0.18; y: parent.height*0.10
                                    width: parent.width*0.45; height: parent.height*0.30
                                    radius: width/2; color: "white"; opacity: 0.40; rotation: -20
                                }
                                Text { anchors.centerIn: parent; text: "10"; color: "white"; font.bold: true; font.pixelSize: 18 }
                            }
                        }
                    }
                    onClicked: gameController.addTen()
                }

                // +1 Butonu
                Button {
                    width: 150; height: 56 
                    background: Rectangle { color: cfg.btnChkColor; radius: 8; border.color: cfg.btnChkBorder; border.width: 2 }
                    contentItem: Item {
                        Row {
                            anchors.centerIn: parent; spacing: 10
                            Text { text: "+"; color: "#FFFFFF"; font.bold: true; font.pixelSize: 28; verticalAlignment: Text.AlignVCenter }
                            Rectangle {
                                width: 40; height: 40; radius: 20 
                                color: cfg.beadOrange; border.color: cfg.beadBorder; border.width: 2
                                Rectangle {
                                    x: parent.width*0.18; y: parent.height*0.10
                                    width: parent.width*0.45; height: parent.height*0.30
                                    radius: width/2; color: "white"; opacity: 0.40; rotation: -20
                                }
                                Text { anchors.centerIn: parent; text: "1"; color: "white"; font.bold: true; font.pixelSize: 18 }
                            }
                        }
                    }
                    onClicked: gameController.addCounter()
                }

                // Kontrol Et Butonu
                Button {
                    text: "Kontrol Et ✔️"
                    width: 160; height: 56 
                    background: Rectangle { color: cfg.btnChkColor; radius: 8; border.color: cfg.btnChkBorder; border.width: 2 }
                    contentItem: Text {
                        text: parent.text; color: "#ffffff"; font.bold: true; font.pixelSize: 18 
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        gameController.checkTenFrame()
                        if (gameModel.isCorrect) {
                            correctSound.play()
                            nextGameTimer.start() // YENİ: Başarılı olunca 2 saniyelik zamanlayıcı başlar
                        } else {
                            wrongSound.play()
                        }
                    }
                }
            }
        }
    }
}