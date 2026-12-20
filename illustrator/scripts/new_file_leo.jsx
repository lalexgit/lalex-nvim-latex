//@target illustrator
// ============================================================================
// LALEX - Nueva figura tecnica para libro / memoria de calculo
// ----------------------------------------------------------------------------
// * Desde Neovim (Alt+f): illustrator-figuresLeo.py escribe en %TEMP% el
//   archivo leo_illustrator_target.txt (linea 1 = carpeta, linea 2 = nombre).
// * Manual: Archivo > Secuencias de comandos > new_file_leo (pide el nombre).
// Crea un documento en mm, CMYK (negro puro K100), 300 ppi, con las capas de
// ingenieria estructural y lo guarda como PDF editable listo para
// \includegraphics. Si el PDF ya existe, lo abre en lugar de sobrescribirlo.
// Estricto ECMAScript 3 (ExtendScript): solo var, function y bucles for.
// ============================================================================

// Evita el aviso de "secuencia de comandos externa" al lanzarlo desde Neovim
app.preferences.setBooleanPreference("ShowExternalJSXWarning", false);

var LALEX_FIG = {
    anchoMM: 150,
    altoMM: 150,
    capas: [
        "01_Grilla_y_Ejes",
        "02_Estructura",
        "03_Apoyos_y_Vinculos",
        "04_Cargas_y_Diagramas",
        "05_Cotas",
        "06_Texto_LaTeX"
    ],
    capaActiva: "02_Estructura",
    puente: "leo_illustrator_target.txt",
    ultimaCarpeta: "leo_illustrator_lastdir.txt"
};

function mmToPt(mm) {
    return mm * 2.834645669;
}

function recortar(s) {
    return String(s).replace(/^\s+|\s+$/g, "");
}

function nombreValido(s) {
    // Quita caracteres no permitidos en Windows y la extension si la trae
    var limpio = recortar(s).replace(/[\\\/:*?"<>|]/g, "_");
    return limpio.replace(/\.(pdf|ai)$/i, "");
}

function leerTexto(f) {
    var t = "";
    if (f.exists) {
        f.encoding = "UTF-8";
        if (f.open("r")) {
            t = f.read();
            f.close();
        }
    }
    return t;
}

function escribirTexto(f, t) {
    f.encoding = "UTF-8";
    if (f.open("w")) {
        f.write(t);
        f.close();
    }
}

function cmyk(c, m, y, k) {
    var col = new CMYKColor();
    col.cyan = c;
    col.magenta = m;
    col.yellow = y;
    col.black = k;
    return col;
}

function crearMuestrasLalex(doc) {
    // Muestras basicas: negro puro y grises para achurados / cotas
    var datos = [
        ["LALEX Negro K100", cmyk(0, 0, 0, 100)],
        ["LALEX Gris K55", cmyk(0, 0, 0, 55)],
        ["LALEX Gris K20", cmyk(0, 0, 0, 20)],
        ["LALEX Diagrama (+)", cmyk(20, 0, 0, 0)],
        ["LALEX Diagrama (-)", cmyk(0, 20, 0, 0)]
    ];
    var grupo = null;
    var i, sw;
    try {
        grupo = doc.swatchGroups.add();
        grupo.name = "LALEX";
    } catch (e1) {
        grupo = null;
    }
    for (i = 0; i < datos.length; i++) {
        try {
            sw = doc.swatches.add();
            sw.name = datos[i][0];
            sw.color = datos[i][1];
            if (grupo !== null) {
                grupo.addSwatch(sw);
            }
        } catch (e2) {
            // La muestra es opcional: el documento sigue siendo valido
        }
    }
}

function crearCapas(doc) {
    var i, capa;
    var activa = null;
    // La capa por defecto pasa a ser la inferior (01); cada add() queda encima
    doc.layers[0].name = LALEX_FIG.capas[0];
    for (i = 1; i < LALEX_FIG.capas.length; i++) {
        capa = doc.layers.add();
        capa.name = LALEX_FIG.capas[i];
    }
    for (i = 0; i < doc.layers.length; i++) {
        if (doc.layers[i].name === LALEX_FIG.capaActiva) {
            activa = doc.layers[i];
        }
    }
    if (activa !== null) {
        doc.activeLayer = activa;
    }
}

function opcionesPDF() {
    var o = new PDFSaveOptions();
    o.compatibility = PDFCompatibility.ACROBAT5;  // PDF 1.4: sin capas OCG, ideal para pdfLaTeX/LuaLaTeX
    o.preserveEditability = true;                 // Alt+f lo vuelve a abrir editable
    o.optimizeForWeb = false;
    o.generateThumbnails = false;
    o.viewAfterSaving = false;
    return o;
}

function main() {
    var tempDir = Folder.temp.fsName;
    var bridgeFile = new File(tempDir + "\\" + LALEX_FIG.puente);
    var lastDirFile = new File(tempDir + "\\" + LALEX_FIG.ultimaCarpeta);

    var exportDir = Folder.myDocuments.fsName + "\\Figuras";
    var nombre = "";
    var desdeNeovim = false;
    var lineas, guardada, respuesta;

    if (bridgeFile.exists) {
        lineas = leerTexto(bridgeFile).split(/\r?\n/);
        bridgeFile.remove();
        if (lineas.length > 0 && recortar(lineas[0]) !== "") {
            exportDir = recortar(lineas[0]);
        }
        if (lineas.length > 1) {
            nombre = nombreValido(lineas[1]);
        }
        desdeNeovim = true;
    } else {
        guardada = recortar(leerTexto(lastDirFile));
        if (guardada !== "") {
            exportDir = guardada;
        }
        respuesta = prompt(
            "Nombre de la nueva figura (sin extensi\u00f3n):\nCarpeta destino: " + exportDir,
            "figura",
            "LALEX \u00b7 Nueva figura"
        );
        if (respuesta === null) {
            return;
        }
        nombre = nombreValido(respuesta);
    }

    if (nombre === "") {
        alert("El nombre de la figura est\u00e1 vac\u00edo.");
        return;
    }

    // Recordar la ultima carpeta para ejecuciones manuales
    escribirTexto(lastDirFile, exportDir);

    var carpeta = new Folder(exportDir);
    if (!carpeta.exists && !carpeta.create()) {
        alert("No se pudo crear la carpeta:\n" + exportDir);
        return;
    }

    var exportFile = new File(carpeta.fsName + "\\" + nombre + ".pdf");
    if (exportFile.exists) {
        // Nunca sobrescribir una figura existente: se abre para editarla
        app.open(exportFile);
        return;
    }

    var preset = new DocumentPreset();
    preset.units = RulerUnits.Millimeters;
    preset.width = mmToPt(LALEX_FIG.anchoMM);
    preset.height = mmToPt(LALEX_FIG.altoMM);
    preset.colorMode = DocumentColorSpace.CMYK;
    preset.rasterResolution = DocumentRasterResolution.HighResolution;
    preset.title = nombre;

    var doc = app.documents.addDocument("Print", preset);
    doc.rulerUnits = RulerUnits.Millimeters;

    crearCapas(doc);
    crearMuestrasLalex(doc);

    try {
        doc.saveAs(exportFile, opcionesPDF());
        if (!desdeNeovim) {
            alert("Figura creada y guardada como PDF editable en:\n" + exportFile.fsName +
                  "\n\nCapas: " + LALEX_FIG.capas.join(", ") +
                  "\nAl terminar: Archivo > Secuencias de comandos > exportar_figura_latex");
        }
    } catch (e) {
        alert("Error al guardar el documento PDF:\n" + e.message);
    }
}

main();
