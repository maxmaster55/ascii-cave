// The only text item: letters that stand exactly in the cells of the grid. Rows are joined with \n.
import QtQuick

Text {
    // whole cells, where Qt would count the overhang of the last letter and row
    width: Math.round(implicitWidth / Theme.cellW) * Theme.cellW
    height: lineCount * Theme.cellH
    topPadding: -1 // the letters stand on pixel row 16 of a cell; Qt alone puts them on 17
    color: Theme.text
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
    font {
        family: Theme.family
        pixelSize: Theme.px
        hintingPreference: Font.PreferFullHinting
        kerning: false
        letterSpacing: Theme.fix
        features: ({ calt: 0, liga: 0 })
    }
    lineHeight: Theme.cellH
    lineHeightMode: Text.FixedHeight
}
