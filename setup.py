from setuptools import setup, find_packages

setup(
    name="todays-number",
    version="1.0.0",
    description="Bugünün Numarası - 1'den 20'ye sayı öğretme oyunu (PySide6/QML)",
    author="Ayse K.",
    python_requires=">=3.9",

    # src/ layout: paketleri src altında ara
    package_dir={"": "src"},
    packages=find_packages(where="src"),

    # Paket içindeki veri dosyaları (resimler, QML dosyaları)
    # MANIFEST.in ile birlikte çalışır; sdist ve wheel her ikisinde de dahil edilir
    package_data={
        "todays_number": [
            "asset/*.png",          # Görseller
            "views/*.qml",          # QML arayüz dosyaları
        ],
    },

    # Konsol penceresi açmadan çalıştırmak için GUI entry point
    entry_points={
        "gui_scripts": [
            "todays-number = todays_number.main:main",
        ],
    },

    install_requires=[
        "PySide6",
    ],

    classifiers=[
        "Programming Language :: Python :: 3",
        "Operating System :: OS Independent",
    ],
)
