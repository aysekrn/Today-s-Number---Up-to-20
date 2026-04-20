import sys
import os
import importlib.resources

from PySide6.QtGui import QGuiApplication, QSurfaceFormat
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QUrl

# Ana paketten modüler import (build sonrası doğru çalışması için)
from todays_number.models.game_model import GameModel
from todays_number.controllers.game_controller import GameController


def get_resource_path(package: str, resource: str) -> str:
    """
    importlib.resources kullanarak paket içindeki bir dosyanın
    mutlak yolunu döndürür. Hem geliştirme hem de build sonrası
    (bdist_wheel / cx_Freeze vb.) ortamda doğru çalışır.
    """
    ref = importlib.resources.files(package).joinpath(resource)
    # Python 3.9+ — as_file context manager ile geçici yol al
    with importlib.resources.as_file(ref) as path:
        return str(path)


def main():
    os.environ["QT_QUICK_CONTROLS_STYLE"] = "Basic"

    # Şeffaflık ayarı (ApplicationWindow başlamadan önce yapılmalı)
    fmt = QSurfaceFormat()
    fmt.setAlphaBufferSize(8)
    QSurfaceFormat.setDefaultFormat(fmt)

    app = QGuiApplication(sys.argv)

    model      = GameModel()
    controller = GameController(model)

    # GC koruması
    app.model      = model
    app.controller = controller

    engine = QQmlApplicationEngine()

    ctx = engine.rootContext()
    ctx.setContextProperty("gameModel",      model)
    ctx.setContextProperty("gameController", controller)

    # importlib.resources ile asset klasörünün yolunu al ve QML'e geç
    # QML dosyaları "file://" önekli URL kullandığı için dizin yolunu string olarak veriyoruz
    asset_pkg  = "todays_number.asset"
    asset_ref  = importlib.resources.files(asset_pkg)
    with importlib.resources.as_file(asset_ref) as asset_dir:
        asset_dir_url = QUrl.fromLocalFile(str(asset_dir)).toString()
        ctx.setContextProperty("assetDir", asset_dir_url)

    # importlib.resources ile views klasörünün yolunu al
    views_pkg = "todays_number.views"
    qml_path  = get_resource_path(views_pkg, "main.qml")
    engine.load(QUrl.fromLocalFile(qml_path))

    if not engine.rootObjects():
        sys.exit(-1)

    sys.exit(app.exec())


if __name__ == "__main__":
    main()
