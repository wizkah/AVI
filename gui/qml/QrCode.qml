import QtQuick

// Ein QR-Code: immer dunkel auf hell mit freiem Rand, sonst lesen ihn Kameras nicht.
Canvas {
    id: code

    required property var matrix

    implicitWidth: 240
    implicitHeight: width
    onMatrixChanged: requestPaint()
    onPaint: {
        const context = getContext("2d")
        context.fillStyle = "white"
        context.fillRect(0, 0, width, height)
        const size = matrix.size || 0
        if (!size)
            return
        // Ganze Pixel je Modul, damit keine Nähte entstehen; rundherum mindestens vier Module frei.
        const module = Math.floor(width / (size + 8))
        const margin = Math.floor((width - module * size) / 2)
        context.fillStyle = "black"
        for (let i = 0; i < size * size; ++i) {
            if (matrix.bits[i] === "1")
                context.fillRect(margin + (i % size) * module, margin + Math.floor(i / size) * module, module, module)
        }
    }
}
