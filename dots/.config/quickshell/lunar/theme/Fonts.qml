pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    FontLoader {
        id: wosdRoundelayRegular
        source: "../assets/fonts/wosd/roundelay/Roundelay-Regular.otf"
    }

    FontLoader {
        id: wosdRoundelayBold
        source: "../assets/fonts/wosd/roundelay/Roundelay-Bold.otf"
    }

    FontLoader {
        id: wosdLokanovaRegular
        source: "../assets/fonts/wosd/lokanova/LokanovaRoundedDemo.otf"
    }

    FontLoader {
        id: wosdLokanovaMedium
        source: "../assets/fonts/wosd/lokanova/LokanovaRoundedDemo-Medium.otf"
    }

    FontLoader {
        id: wosdLokanovaSemiBold
        source: "../assets/fonts/wosd/lokanova/LokanovaRoundedDemo-SemiBold.otf"
    }

    FontLoader {
        id: wosdBeonRegular
        source: "../assets/fonts/wosd/beon/Beon-Regular.otf"
    }

    FontLoader {
        id: robotoFlex
        source: "../assets/fonts/material/flex/RobotoFlex-VariableFont.ttf"
    }

    FontLoader {
        id: materialSymbolsRounded
        source: "../assets/fonts/material/MaterialSymbolsRounded.ttf"
    }

    readonly property string wosdRoundelayRegularFamily: wosdRoundelayRegular.name || ""
    readonly property string wosdRoundelayBoldFamily: wosdRoundelayBold.name || wosdRoundelayRegularFamily
    readonly property string wosdLokanovaRegularFamily: wosdLokanovaRegular.name || ""
    readonly property string wosdLokanovaMediumFamily: wosdLokanovaMedium.name || wosdLokanovaRegularFamily
    readonly property string wosdLokanovaSemiBoldFamily: wosdLokanovaSemiBold.name || wosdLokanovaMediumFamily
    readonly property string wosdBeonRegularFamily: wosdBeonRegular.name || ""
    readonly property string robotoFlexFamily: robotoFlex.name || ""
    readonly property string materialSymbolsFamily: materialSymbolsRounded.name || "Material Symbols Rounded"
    // Change this one property to audition workspace OSD fonts globally.
    readonly property string wosdFamily: wosdBeonRegularFamily
}
