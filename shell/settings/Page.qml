// One page of settings: a column of Entry, Head and Line.
import QtQuick
import qs

Column {
    property string name
    property bool any: Array.from(children).some(c => c.fits) // while finding: something on this page fits
    width: Theme.x(104)
    spacing: Theme.cellH
}
