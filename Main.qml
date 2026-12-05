import QtQuick

import "theme"
import "components"
import "pages"

Item {
    id: mainViewer
    width: 600
    height: 800
    visible: true

    signal mainLoadCompleted()

    ThemeManager {
        id: appTheme
    }

    TerminalMainPage {
        id: terminalPage
        anchors.fill: parent

        theme: appTheme
        backend: myBackend            // فرض می‌کنیم myBackend در main.cpp به context داده شده
    }

    Component.onCompleted: {
        mainLoadCompleted.connect(myBackend.onMainLoadCompleted)

        mainLoadCompleted()
    }

    Connections{
        target: myBackend

        function onSetQmlTittle(_str)
        {
            console.log(_str)
        }
    }
}
