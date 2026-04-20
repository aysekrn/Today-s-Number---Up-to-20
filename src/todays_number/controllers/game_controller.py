from PySide6.QtCore import QObject, Slot, Signal

# Ana paketten import - build sonrası doğru çalışması için
from todays_number.models.game_model import GameModel
from todays_number.controllers.bee_placement import calculate_new_bee_position


class GameController(QObject):
    """
    Oyun akışı: Menü → Arı Oyunu → Ten Frame → Kart Oyunu → Menü/Sıradaki
    """

    showMenuScreen     = Signal()
    showBeeScreen      = Signal()
    showTenFrameScreen = Signal()
    showHoneycombScreen = Signal()
    showCardScreen     = Signal()

    def __init__(self, model: GameModel, parent=None):
        super().__init__(parent)
        self.model = model

    # ══════════════════════════════════════════════════════════════════
    #  GENEL AKIŞ
    # ══════════════════════════════════════════════════════════════════

    @Slot(int)
    def startGame(self, target_number: int):
        """Menüden sayı seçilince Arı oyununu başlatır."""
        self.model.setTargetNumber(target_number)
        
        # EKLENEN KISIM: Kart oyunundaki soru numarasını da seçilen sayıya eşitliyoruz
        self.model.setCardNumber(target_number) 
        
        self._reset_bee_state()
        self.model.setStage(GameModel.STAGE_BEE)
        self.showBeeScreen.emit()

    @Slot()
    def returnToMenu(self):
        self.model.setStage(GameModel.STAGE_MENU)
        self.showMenuScreen.emit()

    # ══════════════════════════════════════════════════════════════════
    #  ARI OYUNU
    # ══════════════════════════════════════════════════════════════════

    def _reset_bee_state(self):
        n = self.model.getTargetNumber()
        self.model.setCurrentBees(0)
        self.model.setIsWinner(False)
        self.model.setCheckState(0)
        self.model.setInstructionText(f"Çiçeğe {n} arı kondurun!")

    @Slot()
    def addBee(self):
        if self.model.getIsWinner():
            return
        self.model.setCurrentBees(self.model.getCurrentBees() + 1)
        self.model.setCheckState(0)
        self.model.setInstructionText(f"Çiçeğe {self.model.getTargetNumber()} arı kondurun!")

    @Slot()
    def removeBee(self):
        if self.model.getIsWinner():
            return
        current = self.model.getCurrentBees()
        if current > 0:
            self.model.setCurrentBees(current - 1)
            self.model.setCheckState(0)
            self.model.setInstructionText(f"Çiçeğe {self.model.getTargetNumber()} arı kondurun!")

    @Slot()
    def checkBees(self):
        if self.model.getIsWinner():
            return
        current = self.model.getCurrentBees()
        target  = self.model.getTargetNumber()
        if current == target:
            self.model.setIsWinner(True)
            self.model.setCheckState(1)
            self.model.setInstructionText("Harika! Doğru bildiniz 🎉 Şimdi Ten Frame oyununa geçiyoruz!")
        elif current > target:
            self.model.setCheckState(-1)
            self.model.setInstructionText("Çok fazla! Fazlalıkları tıklayıp uçurabilirsin.")
        else:
            self.model.setCheckState(-1)
            self.model.setInstructionText("Eksik. Biraz daha arı kondurmalısın.")

    @Slot()
    def proceedToTenFrame(self):
        """Arı oyunu kazanılınca Ten Frame'e geç."""
        self._reset_tenframe_state()
        self.model.setStage(GameModel.STAGE_TENFRAME)
        self.showTenFrameScreen.emit()

    @Slot('QVariantList', 'QVariantList', result='QVariantList')
    def calculateNewBeePosition(self, existing_x, existing_y):
        # Ana paketten import edilmiş fonksiyon kullanılıyor
        return calculate_new_bee_position(existing_x, existing_y)

    # ══════════════════════════════════════════════════════════════════
    #  TEN FRAME OYUNU
    # ══════════════════════════════════════════════════════════════════

    def _reset_tenframe_state(self):
        n = self.model.getTargetNumber()
        self.model.setCurrentCount(0)
        self.model.bead_colors = []
        self.model.setFeedbackMessage(f"{n} sayısını çerçeveye yerleştir!")
        self.model.setIsCorrect(False)

    @Slot(int, result=str)
    def getBeadColor(self, index: int) -> str:
        colors = self.model.bead_colors
        if 0 <= index < len(colors):
            return colors[index]
        return "orange"

    @Slot()
    def addCounter(self):
        if self.model.getCurrentCount() < 20:
            self.model.bead_colors.append("orange")
            self.model.setCurrentCount(self.model.getCurrentCount() + 1)

    @Slot()
    def addTen(self):
        current = self.model.getCurrentCount()
        new_val = min(current + 10, 20)
        if new_val != current:
            for _ in range(new_val - current):
                self.model.bead_colors.append("green")
            self.model.setCurrentCount(new_val)

    @Slot()
    def removeCounter(self):
        if self.model.getCurrentCount() > 0:
            self.model.bead_colors.pop()
            self.model.setCurrentCount(self.model.getCurrentCount() - 1)

    @Slot()
    def checkTenFrame(self):
        current = self.model.getCurrentCount()
        target  = self.model.getTargetNumber()
        if current == target:
            self.model.setIsCorrect(True)
            self.model.setFeedbackMessage("🎉 Harika! Ten Frame'de doğru bildin!")
        else:
            self.model.setIsCorrect(False)
            diff = target - current
            if diff > 0:
                self.model.setFeedbackMessage(f"❌ {diff} tane daha ekle.")
            else:
                self.model.setFeedbackMessage(f"❌ {-diff} tane çıkar.")

    @Slot()
    def proceedToHoneycomb(self):
        """Ten Frame kazanılınca Honeycomb oyununa geç."""
        self.model.generate_honeycomb_numbers(self.model.getTargetNumber())
        self.model.setStage(GameModel.STAGE_HONEYCOMB)
        self.showHoneycombScreen.emit()

    # ══════════════════════════════════════════════════════════════════
    #  HONEYCOMB OYUNU
    # ══════════════════════════════════════════════════════════════════

    honeycombCorrectClicked = Signal(int, int)   # index, flowerIndex
    honeycombWrongClicked   = Signal(int)
    honeycombGameWon        = Signal()

    @Slot(int, int)
    def checkHoneycombCell(self, index: int, clicked_number: int):
        target = self.model.getTargetNumber()
        if clicked_number == target:
            flower_index = self.model.honeycomb_found_count % 4
            self.model.honeycomb_found_count += 1
            self.honeycombCorrectClicked.emit(index, flower_index)
            if self.model.honeycomb_found_count >= target:
                self.honeycombGameWon.emit()
        else:
            self.honeycombWrongClicked.emit(index)

    @Slot()
    def proceedToCardGame(self):
        """Honeycomb oyunu kazanılınca Kart oyununa geç."""
        self.model.generate_card_round()
        self.model.setCardMessage("Doğru sayıyı bul! 🃏")
        self.model.setStage(GameModel.STAGE_CARD)
        self.showCardScreen.emit()

    # ══════════════════════════════════════════════════════════════════
    #  KART OYUNU
    # ══════════════════════════════════════════════════════════════════

    @Slot(int)
    def checkCardAnswer(self, selected_number: int):
        if self.model.check_card_answer(selected_number):
            self.model.setCardMessage("Harika! Doğru bildin! 🎉")
            self.model.setCardCorrect(True)
        else:
            self.model.setCardMessage("Eyvah, yanlış! Tekrar dene. ❌")
            self.model.setCardCorrect(False)

    @Slot()
    def nextNumber(self):
        """Kart oyunu tamamlandıktan sonra sıradaki sayıya geç veya menüye dön."""
        current_target = self.model.getTargetNumber()
        if current_target < 20:
            self.startGame(current_target + 1)
        else:
            self.model.setInstructionText("Tebrikler! Tüm sayıları tamamladın! 🏆")
            self.returnToMenu()