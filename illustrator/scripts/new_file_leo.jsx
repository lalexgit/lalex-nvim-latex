// Crear nueva figura en mm (150 x 150 mm) y guardar como PDF editable
// Compatible con Neovim (Alt+f) y con ejecución manual desde Illustrator

app.preferences.setBooleanPreference("ShowExternalJSXWarning", false);

function mmToPt(mm) {
    return mm * 2.83464567;
}

function trimStr(s) {
    return s.replace(/^\s+|\s+$/g, "");
}

function main() {
    var tempDir = Folder.temp.fsName;
    var bridgeFile = new File(tempDir + "\\leo_illustrator_target.txt");
    var lastDirFile = new File(tempDir + "\\leo_illustrator_lastdir.txt");

    var defaultDir = "C:\\LEO\\LALEX-HP Prime\\LALEX-doc\\Figuras";
    var exportDir = defaultDir;
    var nombreExtraido = "";
    var desdeNeovim = false;

    if (bridgeFile.exists) {
        bridgeFile.encoding = "UTF-8";
        if (bridgeFile.open("r")) {
            var dirLine = bridgeFile.readln();
            var nameLine = bridgeFile.readln();
            bridgeFile.close();
            bridgeFile.remove();

            if (dirLine) exportDir = trimStr(dirLine);
            if (nameLine) nombreExtraido = trimStr(nameLine);
            desdeNeovim = true;
        }
    } else {
        if (lastDirFile.exists) {
            lastDirFile.encoding = "UTF-8";
            if (lastDirFile.open("r")) {
                var savedDir = trimStr(lastDirFile.read());
                lastDirFile.close();
                if (savedDir !== "") exportDir = savedDir;
            }
        }
        var respuesta = prompt(
            "Nombre de la nueva figura (sin extensión):\nCarpeta destino: " + exportDir,
            "geoLeo",
            "Nueva Figura LaTeX"
        );
        if (respuesta === null) return;
        nombreExtraido = trimStr(respuesta);
    }

    if (nombreExtraido === "") {
        alert("El nombre de la figura está vacío.");
        return;
    }

    // Recordar la última carpeta de proyecto para ejecuciones manuales
    lastDirFile.encoding = "UTF-8";
    if (lastDirFile.open("w")) {
        lastDirFile.write(exportDir);
        lastDirFile.close();
    }

    var folderObj = new Folder(exportDir);
    if (!folderObj.exists) {
        folderObj.create();
    }

    var docPreset = new DocumentPreset();
    docPreset.units = RulerUnits.Millimeters;
    docPreset.width = mmToPt(150);
    docPreset.height = mmToPt(150);
    docPreset.title = nombreExtraido;

    var doc = app.documents.addDocument("Print", docPreset);
    doc.rulerUnits = RulerUnits.Millimeters;

    var pdfOptions = new PDFSaveOptions();
    pdfOptions.preserveEditability = true;
    pdfOptions.optimizeForWeb = false;
    pdfOptions.compatibility = PDFCompatibility.ACROBAT5;

    var exportPath = folderObj.fsName + "\\" + nombreExtraido + ".pdf";
    var exportFile = new File(exportPath);

    try {
        doc.saveAs(exportFile, pdfOptions);
        if (!desdeNeovim) {
            alert("Documento creado y guardado como PDF editable en:\n" + exportPath);
        }
    } catch (e) {
        alert("Error al guardar el documento PDF:\n" + e.message);
    }
}

main();