// Pictures made of characters, as text with \n between the rows.
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    // Which of the 3 x 5 blocks are on: one number for each row, one bit for each column.
    readonly property var digits: ({ 0: "75557", 1: "26227", 2: "71747", 3: "71717", 4: "55711", 5: "74717", 6: "74757", 7: "71111", 8: "75757", 9: "75717" })

    // A frame of cols x rows. In a line, a title leaves a gap of its own length from the third character on.
    //   title  in the top line
    //   rules  lines across: [{ row, title, from, to }]; title, from and to can be left out
    //   walls  lines down: [{ col, from, to }]; from and to can be left out
    function box(cols, rows, { title = "", rules = [], walls = [] } = {}) {
        const grid = Array.from({ length: rows }, () => Array(cols).fill(" "));
        const across = [{ row: 0, title }, ...rules, { row: rows - 1 }], down = [{ col: 0 }, ...walls, { col: cols - 1 }];
        for (const { col, from = 0, to = rows - 1 } of down) for (let y = from; y <= to; y++) grid[y][col] = "|";
        for (const { row, title = "", from = 0, to = cols - 1 } of across)
            for (let x = from; x <= to; x++) grid[row][x] = grid[row][x] !== " " ? "+" : x >= from + 3 && x < from + 3 + title.length ? " " : "-";
        return grid.map(r => r.join("")).join("\n");
    }

    // The filled and the empty part of a bar; share is 0 to 1.
    function bar(share, cols) {
        const n = Math.round(Math.max(0, Math.min(1, share)) * cols);
        return ["#".repeat(n), ".".repeat(cols - n)];
    }

    // Big digits for a time such as 10:45, each built from its own character: 5 rows high, 10 at scale 2.
    function big(text, scale = 1) {
        const wide = 2 * scale;
        const row = y => [...text].map(c => c === ":" ? (y % 2 ? ":" : " ").repeat(wide)
            : [4, 2, 1].map(bit => (digits[c][y] & bit ? c : " ").repeat(wide)).join("")).join(" ".repeat(scale + 1));
        return Array.from({ length: 5 * scale }, (_, i) => row(Math.floor(i / scale))).join("\n");
    }

    // Exactly cols characters: filled with blanks, or cut.
    function pad(text, cols, right = false) {
        const s = String(text).slice(0, cols);
        return right ? s.padStart(cols) : s.padEnd(cols);
    }
}
