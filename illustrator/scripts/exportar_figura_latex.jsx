//@target illustrator
// ============================================================================
// LALEX - Exportar figura para LaTeX
// ----------------------------------------------------------------------------
// Archivo > Secuencias de comandos > exportar_figura_latex
// 1. Ajusta la mesa de trabajo activa al contorno VISIBLE del dibujo (capas
//    visibles, objetos no ocultos, sin guias; en grupos con mascara usa la
//    mascara) mas un margen configurable (1.5 mm por defecto).
// 2. Guarda un PDF 1.4 limpio (sin capas OCG, sin miniaturas) listo para
//    \includegraphics:
//    * documento .pdf  -> se guarda en el mismo archivo (sigue editable).
//    * documento .ai   -> guarda el .ai y crea el .pdf hermano.
//    * sin guardar     -> pregunta donde guardar el .pdf.
// Estricto ECMAScript 3 (ExtendScript): solo var, function y bucles for.
// ============================================================================

var EXPORT_LALEX = {
    margenMM: 1.5,
    memoria: "lalex_export_margen.txt"
};

var MM = 2.834645669;

function recortar(s) {
    return String(s).replace(/^\s+|\s+$/g, "");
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

function unir(b, c) {
    // Limites [izq, sup, der, inf] con y hacia arriba
    if (b === null) {
        return [c[0], c[1], c[2], c[3]];
    }
    return [Math.min(b[0], c[0]), Math.max(b[1], c[1]), Math.max(b[2], c[2]), Math.min(b[3], c[3])];
}

function limitesMascara(grupo) {
    var i, k;
    for (i = 0; i < grupo.pathItems.length; i++) {
        if (grupo.pathItems[i].clipping) {
            return grupo.pathItems[i].geometricBounds;
        }
    }
    for (k = 0; k < grupo.compoundPathItems.length; k++) {
        if (grupo.compoundPathItems[k].pathItems.length > 0 &&
            grupo.compoundPathItems[k].pathItems[0].clipping) {
            return grupo.compoundPathItems[k].geometricBounds;
        }
    }
    return grupo.visibleBounds;
}

function limitesItem(item) {
    if (item.hidden) {
        return null;
    }
    if (item.typename === "PathItem" && item.guides) {
        return null;
    }
    if (item.typename === "GroupItem" && item.clipped) {
        return limitesMascara(item);
    }
    return item.visibleBounds;
}

function limitesCapa(capa, b) {
    var i, c;
    if (!capa.visible) {
        return b;
    }
    for (i = 0; i < capa.pageItems.length; i++) {
        c = limitesItem(capa.pageItems[i]);
        if (c !== null) {
            b = unir(b, c);
        }
    }
    for (i = 0; i < capa.layers.length; i++) {
        b = limitesCapa(capa.layers[i], b);
    }
    return b;
}

function opcionesPDF(editable, indiceMesa) {
    var o = new PDFSaveOptions();
    o.compatibility = PDFCompatibility.ACROBAT5;  // PDF 1.4, sin capas
    o.preserveEditability = editable;
    o.generateThumbnails = false;
    o.optimizeForWeb = false;
    o.viewAfterSaving = false;
    o.artboardRange = String(indiceMesa + 1);
    return o;
}

function extension(f) {
    var m = /\.([^.\\\/]+)$/.exec(f.fsName);
    return m === null ? "" : m[1].toLowerCase();
}

function sinExtension(nombre) {
    return nombre.replace(/\.[^.]+$/, "");
}

function main() {
    if (app.documents.length === 0) {
        alert("No hay ning\u00fan documento abierto.");
        return;
    }
    var doc = app.activeDocument;
    var sistemaPrevio = app.coordinateSystem;
    app.coordinateSystem = CoordinateSystem.DOCUMENTCOORDINATESYSTEM;

    var memoria = new File(Folder.temp.fsName + "\\" + EXPORT_LALEX.memoria);
    var previo = recortar(leerTexto(memoria));
    var margenTexto = prompt("Margen alrededor del dibujo (mm):", previo !== "" ? previo : String(EXPORT_LALEX.margenMM), "LALEX \u00b7 Exportar figura");
    if (margenTexto === null) {
        app.coordinateSystem = sistemaPrevio;
        return;
    }
    var margen = parseFloat(String(margenTexto).replace(",", "."));
    if (isNaN(margen) || margen < 0) {
        alert("Margen no v\u00e1lido: " + margenTexto);
        app.coordinateSystem = sistemaPrevio;
        return;
    }
    escribirTexto(memoria, String(margen));

    var b = null;
    var i;
    for (i = 0; i < doc.layers.length; i++) {
        b = limitesCapa(doc.layers[i], b);
    }
    if (b === null) {
        alert("No hay objetos visibles que exportar.");
        app.coordinateSystem = sistemaPrevio;
        return;
    }

    var m = margen * MM;
    var idx = doc.artboards.getActiveArtboardIndex();
    doc.artboards[idx].artboardRect = [b[0] - m, b[1] + m, b[2] + m, b[3] - m];
    var anchoMM = (b[2] - b[0] + 2 * m) / MM;
    var altoMM = (b[1] - b[3] + 2 * m) / MM;
    app.coordinateSystem = sistemaPrevio;

    var destino;
    var origen = null;
    var tipo = "";
    try {
        origen = doc.fullName;
        tipo = extension(origen);
    } catch (e) {
        origen = null;  // documento nunca guardado
    }

    try {
        if (origen !== null && tipo === "pdf") {
            destino = origen;
            doc.saveAs(destino, opcionesPDF(true, idx));
        } else if (origen !== null && tipo === "ai") {
            // El .ai sigue siendo el editable; el .pdf hermano es el limpio
            doc.save();
            destino = new File(origen.parent.fsName + "\\" + sinExtension(origen.displayName) + ".pdf");
            doc.saveAs(destino, opcionesPDF(false, idx));
            doc.close(SaveOptions.DONOTSAVECHANGES);
            app.open(origen);
        } else {
            destino = File.saveDialog("Guardar figura PDF para LaTeX", "PDF:*.pdf");
            if (destino === null) {
                return;
            }
            if (extension(destino) !== "pdf") {
                destino = new File(destino.fsName + ".pdf");
            }
            doc.saveAs(destino, opcionesPDF(true, idx));
        }
    } catch (e2) {
        alert("No se pudo guardar el PDF:\n" + e2.message);
        return;
    }

    alert("Figura lista para LaTeX (" + anchoMM.toFixed(1) + " \u00d7 " + altoMM.toFixed(1) + " mm, margen " + margen + " mm):\n" +
          destino.fsName + "\n\n\\includegraphics{" + destino.parent.displayName + "/" + sinExtension(destino.displayName) + "}");
}

main();
