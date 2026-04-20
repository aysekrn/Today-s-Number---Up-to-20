# Bugünün Numarası (Today's Number)

1'den 20'ye kadar sayıları üç aşamalı oyunla öğreten PySide6/QML uygulaması.

## Kurulum

```bash
pip install .
```

## Çalıştırma

```bash
todays-number
```

Veya doğrudan:

```bash
python -m todays_number.main
```

## Build (wheel)

```bash
pip install build
python -m build
```

## Proje Yapısı

```
src/
└── todays_number/
    ├── __init__.py
    ├── main.py                  # Giriş noktası; importlib.resources ile yol çözümü
    ├── asset/                   # Görseller (PNG)
    │   ├── backcard.png
    │   ├── bee.png
    │   ├── flower.png
    │   └── hive.png
    ├── controllers/
    │   ├── __init__.py
    │   ├── bee_placement.py
    │   └── game_controller.py
    ├── models/
    │   ├── __init__.py
    │   └── game_model.py
    └── views/                   # QML dosyaları
        ├── __init__.py
        ├── main.qml
        ├── MenuScreen.qml
        ├── BeeGameScreen.qml
        ├── TenFrameScreen.qml
        └── CardGameScreen.qml
```
