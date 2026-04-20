import QtQuick
import QtQuick.Controls

Item {
    id: cardScreen

    property var cardColors: ["#d81b60", "#00bcd4", "#4caf50", "#e53935"]
    property int cardWidth: 100
    property int cardHeight: 145

    // Doğru cevabın rengini aşağıdaki kartlardan bulan fonksiyon
    function getCorrectColor() {
        if (!gameModel || !gameModel.cardOptions) return "#8e44ad";
        var correctAns = String(gameModel.cardNumber + 1);
        for (var i = 0; i < gameModel.cardOptions.length; i++) {
            if (String(gameModel.cardOptions[i]) === correctAns) {
                return cardColors[i % cardColors.length];
            }
        }
        return "#8e44ad"; // Her ihtimale karşı varsayılan renk
    }

    Component {
        id: backCardComponent
        Rectangle {
            width: cardWidth
            height: cardHeight
            radius: 12
            color: "#f0ecf8"
            border.color: "#c0b4d8"
            border.width: 2
            clip: true

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.strokeStyle = "#c0b4d8"
                    ctx.lineWidth = 1
                    var step = 10
                    for (var i = -height; i < width + height; i += step) {
                        ctx.beginPath(); ctx.moveTo(i, 0); ctx.lineTo(i + height, height); ctx.stroke()
                        ctx.beginPath(); ctx.moveTo(i, 0); ctx.lineTo(i - height, height); ctx.stroke()
                    }
                }
            }
        }
    }

    // ── Arka plan dairesi ─────────────────────────────────────────
    Rectangle {
        id: bgPurple
        width: parent.width
        height: parent.height
        anchors.centerIn: parent
        radius: width / 2
        color: "#FFFDE7"
        border.color: "transparent"
        border.width: 0
        clip: true

        Column {
            anchors.centerIn: parent
            spacing: 35
            width: 700

            // ── Soru Kutusu ve Çarpı (Kapatma) Butonu ──
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 540
                height: 110
                color: "#f3e8fc"
                radius: 15
                border.color: "#c39bd3"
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
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        text: "Bugünün sayısı " + gameModel.cardNumber
                        font.pixelSize: 28
                        font.bold: true
                        color: "#2c3e50"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        text: gameModel.cardNumber + " sayısından sonra ne gelir?"
                        font.pixelSize: 20
                        color: "#7b1fa2"
                        font.bold: true
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }
            }

            // Orta kart sırası
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 15

                Loader { sourceComponent: backCardComponent }

                Rectangle {
                    width: cardWidth
                    height: cardHeight
                    radius: 12
                    color: "#fffef5"
                    border.color: "#e6e6e6"
                    border.width: 1

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 6
                        color: "transparent"
                        border.color: "#f39c12"
                        border.width: 2
                        radius: 8
                    }
                    Text {
                        text: gameModel.cardNumber
                        font.pixelSize: 14; font.bold: true
                        font.underline: (text === "6" || text === "9")
                        color: "#f39c12"
                        anchors.top: parent.top; anchors.left: parent.left; anchors.margins: 9
                    }
                    Text {
                        anchors.centerIn: parent
                        text: gameModel.cardNumber
                        font.pixelSize: 60; font.bold: true
                        font.underline: (text === "6" || text === "9")
                        color: "#f39c12"
                        style: Text.Outline
                        styleColor: Qt.darker("#f39c12", 1.2)
                    }
                    Text {
                        text: gameModel.cardNumber
                        font.pixelSize: 14; font.bold: true
                        font.underline: (text === "6" || text === "9")
                        color: "#f39c12"
                        anchors.bottom: parent.bottom; anchors.right: parent.right; anchors.margins: 9
                        rotation: 180
                    }
                }

                // Soru işareti kartı — doğru bilince cevap sayısını göster
                Rectangle {
                    width: cardWidth
                    height: cardHeight
                    radius: 12
                    color: gameModel.cardCorrect ? "#fffef5" : "#f0ecf8"
                    border.color: gameModel.cardCorrect ? "#e6e6e6" : "#c0b4d8"
                    border.width: gameModel.cardCorrect ? 1 : 2

                    // Doğru bilindiyse kart çerçevesi
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 6
                        color: "transparent"
                        border.color: getCorrectColor() 
                        border.width: 2.5
                        radius: 8
                        visible: gameModel.cardCorrect
                    }

                    // Sol üst köşe rakamı (sadece doğruysa)
                    Text {
                        visible: gameModel.cardCorrect
                        text: gameModel.cardNumber + 1
                        font.pixelSize: 14; font.bold: true
                        font.underline: (text === "6" || text === "9")
                        color: getCorrectColor() 
                        anchors.top: parent.top; anchors.left: parent.left; anchors.margins: 9
                    }

                    // Ortadaki büyük rakam ya da soru işareti
                    Text {
                        anchors.centerIn: parent
                        text: gameModel.cardCorrect ? (gameModel.cardNumber + 1) : "?"
                        font.pixelSize: gameModel.cardCorrect ? 60 : 70
                        font.bold: true
                        font.underline: (text === "6" || text === "9")
                        color: gameModel.cardCorrect ? getCorrectColor() : "#e74c3c" 
                        style: gameModel.cardCorrect ? Text.Outline : Text.Normal
                        styleColor: Qt.darker(getCorrectColor(), 1.2) 
                    }

                    // Sağ alt köşe rakamı ters (sadece doğruysa)
                    Text {
                        visible: gameModel.cardCorrect
                        text: gameModel.cardNumber + 1
                        font.pixelSize: 14; font.bold: true
                        font.underline: (text === "6" || text === "9")
                        color: getCorrectColor() 
                        anchors.bottom: parent.bottom; anchors.right: parent.right; anchors.margins: 9
                        rotation: 180
                    }
                }

                Loader { sourceComponent: backCardComponent }
            }

            // Seçenek kartları (yanlışsa göster)
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 15
                visible: !gameModel.cardCorrect

                Repeater {
                    model: gameModel.cardOptions
                    delegate: Rectangle {
                        property string myColor: cardColors[index % cardColors.length]
                        width: cardWidth
                        height: cardHeight
                        radius: 12
                        color: "#fffef5"
                        border.color: "#e6e6e6"
                        border.width: 1
                        y: Math.abs(index - (gameModel.cardOptions.length - 1) / 2.0) * 12

                        Rectangle {
                            anchors.fill: parent; anchors.margins: 6
                            color: "transparent"
                            border.color: parent.myColor; border.width: 2.5; radius: 8
                        }
                        Text {
                            text: modelData; font.pixelSize: 14; font.bold: true
                            font.underline: (text === "6" || text === "9")
                            color: parent.myColor
                            anchors.top: parent.top; anchors.left: parent.left; anchors.margins: 9
                        }
                        Text {
                            anchors.centerIn: parent
                            text: modelData; font.pixelSize: 60; font.bold: true
                            font.underline: (text === "6" || text === "9")
                            color: parent.myColor
                            style: Text.Outline
                            styleColor: Qt.darker(parent.myColor, 1.2)
                        }
                        Text {
                            text: modelData; font.pixelSize: 14; font.bold: true
                            font.underline: (text === "6" || text === "9")
                            color: parent.myColor
                            anchors.bottom: parent.bottom; anchors.right: parent.right; anchors.margins: 9
                            rotation: 180
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: gameController.checkCardAnswer(modelData)
                            onEntered: parent.scale = 1.05
                            onExited:  parent.scale = 1.0
                        }
                        Behavior on scale { NumberAnimation { duration: 100 } }
                    }
                }
            }

            // ── Kazanma Durumu: İlerle butonları ───────────────────
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 18
                visible: gameModel.cardCorrect

                Button {
                    text: gameModel.targetNumber < 20 ? "Sıradaki Sayı →" : "🏆 Bitti!"
                    width: 200; height: 50
                    background: Rectangle {
                        radius: 25
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "#66bb6a" }
                            GradientStop { position: 1.0; color: "#43a047" }
                        }
                        border.color: "#2e7d32"; border.width: 2
                    }
                    contentItem: Text {
                        text: parent.text; color: "white"; font.bold: true; font.pixelSize: 18
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: gameController.nextNumber()
                }
            }
        }
    }
}