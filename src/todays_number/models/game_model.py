import random
from PySide6.QtCore import QObject, Property, Signal

class GameModel(QObject):

    STAGE_MENU       = "menu"
    STAGE_BEE        = "bee"
    STAGE_TENFRAME   = "tenframe"
    STAGE_HONEYCOMB  = "honeycomb"
    STAGE_CARD       = "card"

    # Sinyaller
    targetNumberChanged    = Signal()
    stageChanged           = Signal()
    instructionTextChanged = Signal()
    checkStateChanged      = Signal()
    isWinnerChanged        = Signal()
    currentBeesChanged     = Signal()
    currentCountChanged    = Signal()
    feedbackMessageChanged = Signal()
    isCorrectChanged       = Signal()
    cardNumberChanged      = Signal()
    cardOptionsChanged     = Signal()
    cardMessageChanged     = Signal()
    cardCorrectChanged     = Signal()
    # Honeycomb oyunu
    honeycombNumbersListChanged = Signal()
    honeycombTargetNumberChanged = Signal()

    def __init__(self, parent=None):
        super().__init__(parent)
        self._target_number     = 1
        self._stage             = self.STAGE_MENU
        self._instruction_text  = "Oynamak istediğin sayıyı seç!"

        # Arı oyunu
        self._current_bees  = 0
        self._check_state   = 0
        self._is_winner     = False

        # Ten Frame
        self._current_count    = 0
        self._feedback_message = ""
        self._is_correct       = False
        self._bead_colors: list[str] = []

        # Honeycomb oyunu
        self._honeycomb_numbers_list: list = []
        self._honeycomb_found_count: int = 0

        # Kart oyunu
        self._card_number  = 1
        self._card_options = []
        self._card_message = "Hadi başlayalım!"
        self._card_correct = False
        self._generate_card_round()

    # ── targetNumber ─────────────────────────────────────────────────
    def getTargetNumber(self):   return self._target_number
    def setTargetNumber(self, v):
        if self._target_number != v:
            self._target_number = v
            self.targetNumberChanged.emit()
    targetNumber = Property(int, getTargetNumber, setTargetNumber, notify=targetNumberChanged)

    # ── stage ─────────────────────────────────────────────────────────
    def getStage(self):   return self._stage
    def setStage(self, v):
        if self._stage != v:
            self._stage = v
            self.stageChanged.emit()
    stage = Property(str, getStage, setStage, notify=stageChanged)

    # ── instructionText ───────────────────────────────────────────────
    def getInstructionText(self):   return self._instruction_text
    def setInstructionText(self, v):
        if self._instruction_text != v:
            self._instruction_text = v
            self.instructionTextChanged.emit()
    instructionText = Property(str, getInstructionText, setInstructionText, notify=instructionTextChanged)

    # ── checkState ────────────────────────────────────────────────────
    def getCheckState(self):   return self._check_state
    def setCheckState(self, v):
        if self._check_state != v:
            self._check_state = v
            self.checkStateChanged.emit()
    checkState = Property(int, getCheckState, setCheckState, notify=checkStateChanged)

    # ── isWinner ──────────────────────────────────────────────────────
    def getIsWinner(self):   return self._is_winner
    def setIsWinner(self, v):
        if self._is_winner != v:
            self._is_winner = v
            self.isWinnerChanged.emit()
    isWinner = Property(bool, getIsWinner, setIsWinner, notify=isWinnerChanged)

    # ── currentBees ───────────────────────────────────────────────────
    def getCurrentBees(self):   return self._current_bees
    def setCurrentBees(self, v):
        if self._current_bees != v:
            self._current_bees = v
            self.currentBeesChanged.emit()
    currentBees = Property(int, getCurrentBees, setCurrentBees, notify=currentBeesChanged)

    # ── currentCount (Ten Frame) ──────────────────────────────────────
    def getCurrentCount(self):   return self._current_count
    def setCurrentCount(self, v):
        if self._current_count != v:
            self._current_count = v
            self.currentCountChanged.emit()
    currentCount = Property(int, getCurrentCount, setCurrentCount, notify=currentCountChanged)

    # ── feedbackMessage ───────────────────────────────────────────────
    def getFeedbackMessage(self):   return self._feedback_message
    def setFeedbackMessage(self, v):
        if self._feedback_message != v:
            self._feedback_message = v
            self.feedbackMessageChanged.emit()
    feedbackMessage = Property(str, getFeedbackMessage, setFeedbackMessage, notify=feedbackMessageChanged)

    # ── isCorrect (Ten Frame) ─────────────────────────────────────────
    def getIsCorrect(self):   return self._is_correct
    def setIsCorrect(self, v):
        if self._is_correct != v:
            self._is_correct = v
            self.isCorrectChanged.emit()
    isCorrect = Property(bool, getIsCorrect, setIsCorrect, notify=isCorrectChanged)

    @property
    def bead_colors(self):       return self._bead_colors
    @bead_colors.setter
    def bead_colors(self, v):    self._bead_colors = v

    # ── Honeycomb Oyunu ───────────────────────────────────────────────
    def getHoneycombNumbersList(self): return self._honeycomb_numbers_list
    def setHoneycombNumbersList(self, v):
        self._honeycomb_numbers_list = v
        self.honeycombNumbersListChanged.emit()
    honeycombNumbersList = Property(list, getHoneycombNumbersList, setHoneycombNumbersList, notify=honeycombNumbersListChanged)

    def generate_honeycomb_numbers(self, target: int) -> list:
        import random
        total_cells = 28
        target_count = min(target, total_cells)
        numbers = [target] * target_count
        while len(numbers) < total_cells:
            rand_num = random.randint(1, 20)
            if rand_num != target:
                numbers.append(rand_num)
        random.shuffle(numbers)
        self._honeycomb_numbers_list = numbers
        self._honeycomb_found_count = 0
        self.honeycombNumbersListChanged.emit()
        return numbers

    @property
    def honeycomb_found_count(self): return self._honeycomb_found_count
    @honeycomb_found_count.setter
    def honeycomb_found_count(self, v): self._honeycomb_found_count = v

    # ── Kart Oyunu ────────────────────────────────────────────────────
    def getCardNumber(self):   return self._card_number
    def setCardNumber(self, v):
        if self._card_number != v:
            self._card_number = v
            self.cardNumberChanged.emit()
    cardNumber = Property(int, getCardNumber, setCardNumber, notify=cardNumberChanged)

    def getCardOptions(self):   return self._card_options
    def setCardOptions(self, v):
        self._card_options = v
        self.cardOptionsChanged.emit()
    cardOptions = Property(list, getCardOptions, setCardOptions, notify=cardOptionsChanged)

    def getCardMessage(self):   return self._card_message
    def setCardMessage(self, v):
        if self._card_message != v:
            self._card_message = v
            self.cardMessageChanged.emit()
    cardMessage = Property(str, getCardMessage, setCardMessage, notify=cardMessageChanged)

    def getCardCorrect(self):   return self._card_correct
    def setCardCorrect(self, v):
        if self._card_correct != v:
            self._card_correct = v
            self.cardCorrectChanged.emit()
    cardCorrect = Property(bool, getCardCorrect, setCardCorrect, notify=cardCorrectChanged)

    def _generate_card_round(self):
        # DÜZELTME BURADA: Artık rastgele sayı üretmiyor, doğrudan target_number'ı kullanıyor!
        self._card_number = self._target_number 
        
        correct = self._card_number + 1
        opts = [correct]
        
        # Yanlış şıkları üretirken, doğru cevaba yakın mantıklı sayılar seçmesini sağlıyoruz
        min_val = max(0, self._card_number - 3)
        max_val = min(21, self._card_number + 4)
        
        while len(opts) < 4:
            wrong = random.randint(min_val, max_val)
            if wrong not in opts and wrong != self._card_number:
                opts.append(wrong)
                
        random.shuffle(opts)
        self._card_options = opts

    def generate_card_round(self):
        self._generate_card_round()
        self._card_correct = False
        self.cardNumberChanged.emit()
        self.cardOptionsChanged.emit()
        self.cardCorrectChanged.emit()

    def check_card_answer(self, selected):
        return selected == (self._card_number + 1)