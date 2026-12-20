//@target illustrator
// ============================================================================
// LALEX - LaTeX -> Illustrator (formula en curvas vectoriales)
// ----------------------------------------------------------------------------
// Archivo > Secuencias de comandos > LaTeX
// 1. Pide el codigo LaTeX (recuerda el ultimo).
// 2. Compila con pdflatex (standalone) en %TEMP%.
// 3. Convierte las fuentes a curvas con Ghostscript: gswin64c.exe con GS_LIB
//    limpio y, si falla, rungs.exe de TeX Live (ambos con -dNoOutputFonts).
// 4. Inserta el grupo en la capa 06_Texto_LaTeX (si existe) o en la activa.
// Si pdflatex falla, muestra el error exacto extraido del .log.
// Estricto ECMAScript 3 (ExtendScript): solo var, function y bucles for.
// ============================================================================

var pdflatexexe = "pdflatex.exe";
var CAPA_LATEX = "06_Texto_LaTeX";

// Preambulo: paquetes + macros de ingenieria estructural
var PREAMBULO = [
    "\\documentclass{standalone}",
    "\\usepackage[utf8]{inputenc}",
    "\\usepackage[T1]{fontenc}",
    "\\usepackage{amsmath,amsfonts,amssymb,amsthm,latexsym,cancel}",
    "\\usepackage{bm}",
    "\\usepackage{pdfpages}",
    "\\usepackage{tgtermes}",
    "\\usepackage{tikz}",
    "\\usetikzlibrary{arrows.meta}",
    "% --- Macros LALEX ------------------------------------------------------",
    "\\newcommand{\\grados}{^{\\circ}}",
    "\\newcommand{\\unit}[1]{\\mathrm{#1}}",
    "\\newcommand{\\vv}[1]{%",
    "    \\begin{tikzpicture}[baseline=(arg.base)]",
    "        \\node[inner xsep=0pt, inner ysep=1.5pt] (arg) {$#1$};",
    "        \\draw[-{Stealth[length=2.15pt, width=2pt]}] ([yshift=-0.2pt,xshift=0.75pt]arg.north west) -- ([yshift=-0.2pt,xshift=0pt]arg.north east) --++(0.5pt,0);",
    "    \\end{tikzpicture}%",
    "}",
    "% Vectores y matrices en negrita: \\vect{u}, \\mat{K}, \\matT{T} (transpuesta)",
    "\\providecommand{\\vect}[1]{\\bm{#1}}",
    "\\providecommand{\\mat}[1]{\\mathbf{#1}}",
    "\\providecommand{\\matT}[1]{\\mathbf{#1}^{\\mathsf{T}}}",
    "\\providecommand{\\inv}[1]{\\mathbf{#1}^{-1}}",
    "% Derivadas: \\dd, \\dv{f}{x}, \\ddv{f}{x}, \\pdv{f}{x}, \\pddv{f}{x}",
    "\\providecommand{\\dd}{\\mathrm{d}}",
    "\\providecommand{\\dv}[2]{\\frac{\\mathrm{d}#1}{\\mathrm{d}#2}}",
    "\\providecommand{\\ddv}[2]{\\frac{\\mathrm{d}^{2}#1}{\\mathrm{d}#2^{2}}}",
    "\\providecommand{\\pdv}[2]{\\frac{\\partial #1}{\\partial #2}}",
    "\\providecommand{\\pddv}[2]{\\frac{\\partial^{2}#1}{\\partial #2^{2}}}",
    "% Funciones en espanol",
    "\\providecommand{\\sen}{\\operatorname{sen}}",
    "\\providecommand{\\tg}{\\operatorname{tg}}",
    "% Unidades (modo texto o matematico): 12\\kN, 3.5\\kNm, 2\\tfm ...",
    "\\providecommand{\\un}[1]{\\ensuremath{\\,\\mathrm{#1}}}",
    "\\providecommand{\\kN}{\\un{kN}}",
    "\\providecommand{\\kNm}{\\un{kN\\!\\cdot\\! m}}",
    "\\providecommand{\\kNpm}{\\un{kN/m}}",
    "\\providecommand{\\tf}{\\un{tf}}",
    "\\providecommand{\\tfm}{\\un{tf\\!\\cdot\\! m}}",
    "\\providecommand{\\tfpm}{\\un{tf/m}}",
    "\\providecommand{\\kgf}{\\un{kgf}}",
    "\\providecommand{\\kPa}{\\un{kPa}}",
    "\\providecommand{\\MPa}{\\un{MPa}}",
    "\\providecommand{\\GPa}{\\un{GPa}}",
    "\\providecommand{\\m}{\\un{m}}",
    "\\providecommand{\\cm}{\\un{cm}}",
    "\\providecommand{\\mm}{\\un{mm}}",
    "\\providecommand{\\rad}{\\un{rad}}",
    "% Rigideces y resultantes",
    "\\providecommand{\\EI}{\\mathit{EI}}",
    "\\providecommand{\\EA}{\\mathit{EA}}",
    "\\providecommand{\\GJ}{\\mathit{GJ}}",
    "\\providecommand{\\Mu}{M_{u}}",
    "\\providecommand{\\Vu}{V_{u}}",
    "\\providecommand{\\Pu}{P_{u}}",
    "\\begin{document}",
    "\\pagestyle{empty}",
    "\\small"
];

function leerArchivo(f) {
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

// Extrae del .log el primer error "! ..." hasta la linea "l.<n> ..."
function errorDelLog(logFile, lineasPreambulo) {
    var texto = leerArchivo(logFile);
    if (texto === "") {
        return "";
    }
    var lineas = texto.split(/\r?\n/);
    var i, j, m, nUsuario;
    var salida = [];
    for (i = 0; i < lineas.length; i++) {
        if (lineas[i].charAt(0) === "!") {
            for (j = i; j < lineas.length && j < i + 8; j++) {
                salida.push(lineas[j]);
                m = /^l\.(\d+)/.exec(lineas[j]);
                if (m !== null) {
                    nUsuario = parseInt(m[1], 10) - lineasPreambulo;
                    if (nUsuario >= 1) {
                        salida.push("(l\u00ednea " + nUsuario + " de tu c\u00f3digo)");
                    }
                    break;
                }
            }
            break;
        }
    }
    if (salida.length === 0) {
        // Sin "!": puede faltar un paquete o fallar el ejecutable
        for (i = 0; i < lineas.length; i++) {
            if (/not found|Emergency stop|Fatal error/i.test(lineas[i])) {
                salida.push(lineas[i]);
            }
        }
    }
    return salida.join("\n");
}

function capaDestino(doc) {
    var capa = null;
    try {
        capa = doc.layers.getByName(CAPA_LATEX);
    } catch (e) {
        capa = null;
    }
    if (capa !== null && !capa.locked && capa.visible) {
        return capa;
    }
    return doc.activeLayer;
}

function main() {
    if (app.documents.length === 0) {
        alert("Abre o crea un documento antes de insertar LaTeX\n(Alt+f desde Neovim o new_file_leo).");
        return;
    }
    var doc = app.activeDocument;

    var temppath = Folder.temp.fsName;
    var idxTemp = temppath.indexOf("Temporary Internet Files");
    if (idxTemp >= 0) temppath = temppath.substr(0, idxTemp + 4);

    var lastcode = "$$";
    var lastcodefile = new File(temppath + "\\latex2illustrator_lastcode.txt");
    if (lastcodefile.exists) {
        lastcode = leerArchivo(lastcodefile);
    }

    var latexcode = prompt("Introducir c\u00f3digo LaTeX\n(macros: \\vect \\mat \\dv \\pdv \\kN \\kNm \\MPa \\grados ...)", lastcode, "LaTeX");
    if (latexcode === null) {
        return;
    }
    lastcodefile.encoding = "UTF-8";
    if (lastcodefile.open("w")) {
        lastcodefile.write(latexcode);
        lastcodefile.close();
    }

    var i;
    var latexfile = new File(temppath + "\\latex2illustrator.tex");
    latexfile.encoding = "UTF-8";
    latexfile.open("w");
    for (i = 0; i < PREAMBULO.length; i++) {
        latexfile.writeln(PREAMBULO[i]);
    }
    latexfile.writeln(latexcode);
    latexfile.writeln("\\end{document}");
    latexfile.close();

    var pdffile = new File(temppath + "\\latex2illustrator.pdf");
    var outlinefile = new File(temppath + "\\latex2illustrator_out.pdf");
    var logfile = new File(temppath + "\\latex2illustrator.log");
    if (pdffile.exists) pdffile.remove();
    if (outlinefile.exists) outlinefile.remove();
    if (logfile.exists) logfile.remove();

    // Lote de compilacion + vectorizado. La conversion a curvas es la de
    // siempre: gswin64c.exe con GS_LIB vacio y respaldo rungs.exe.
    var batchfile = new File(temppath + "\\latex2illustrator.bat");
    batchfile.encoding = "UTF-8";
    batchfile.open("w");
    batchfile.writeln("@echo off");
    batchfile.writeln("chcp 65001 >nul");
    batchfile.writeln('cd /d "' + temppath + '"');
    batchfile.writeln(pdflatexexe + ' -interaction=nonstopmode -halt-on-error -output-directory="' + temppath + '" "' + temppath + '\\latex2illustrator.tex"');
    batchfile.writeln('if exist "' + temppath + '\\latex2illustrator.pdf" (');
    batchfile.writeln('  set "GS_LIB="');
    batchfile.writeln('  gswin64c.exe -q -dNOPAUSE -dBATCH -sDEVICE=pdfwrite -dNoOutputFonts -sOutputFile="' + temppath + '\\latex2illustrator_out.pdf" "' + temppath + '\\latex2illustrator.pdf" 2>nul');
    batchfile.writeln(')');
    batchfile.writeln('if not exist "' + temppath + '\\latex2illustrator_out.pdf" if exist "' + temppath + '\\latex2illustrator.pdf" (');
    batchfile.writeln('  rungs.exe -q -dNOPAUSE -dBATCH -sDEVICE=pdfwrite -dNoOutputFonts -sOutputFile="' + temppath + '\\latex2illustrator_out.pdf" "' + temppath + '\\latex2illustrator.pdf" 2>nul');
    batchfile.writeln(')');
    batchfile.writeln('del "' + temppath + '\\latex2illustrator.bat"');
    batchfile.close();
    batchfile.execute();

    // Espera controlada (maximo 60 s: TikZ y la primera compilacion tardan)
    var intentos = 0;
    while (batchfile.exists && intentos < 600) {
        $.sleep(100);
        intentos++;
    }

    var importFile = outlinefile.exists ? outlinefile : pdffile;
    if (!importFile.exists) {
        var detalle = errorDelLog(logfile, PREAMBULO.length);
        if (batchfile.exists) {
            alert("pdflatex no termin\u00f3 en 60 s.\nRevisa el log en:\n" + logfile.fsName);
        } else if (detalle !== "") {
            alert("pdflatex fall\u00f3:\n\n" + detalle + "\n\nLog completo:\n" + logfile.fsName);
        } else {
            alert("No se pudo generar el PDF.\n\u00bfEst\u00e1 pdflatex en el PATH?\nRevisa el log en:\n" + logfile.fsName);
        }
        return;
    }
    if (importFile === pdffile) {
        alert("Aviso: Ghostscript no est\u00e1 disponible (gswin64c / rungs).\nSe insert\u00f3 el PDF con fuentes, sin convertir a curvas.");
    }

    var destino = capaDestino(doc);
    var grp;
    try {
        grp = destino.groupItems.createFromFile(importFile);
    } catch (e) {
        alert("No se pudo insertar en la capa \"" + destino.name + "\" (\u00bfbloqueada u oculta?).\n" + e.message);
        return;
    }

    if (grp.pageItems.length === 1 && grp.pageItems[0].typename === "GroupItem") {
        var inner = grp.pageItems[0];
        for (i = inner.pageItems.length; --i >= 0; ) {
            inner.pageItems[i].move(grp, ElementPlacement.PLACEATEND);
        }
    }
    for (var j = grp.pageItems.length; --j >= 0; ) {
        var item = grp.pageItems[j];
        if (item.typename === "PathItem" && !item.filled && !item.stroked) {
            item.remove();
        }
    }
    grp.name = "LaTeX: " + latexcode.substr(0, 40);

    var viewCenter = doc.activeView.centerPoint;
    var grpCenterX = grp.left + grp.width / 2;
    var grpCenterY = grp.top - grp.height / 2;
    grp.translate(viewCenter[0] - grpCenterX, viewCenter[1] - grpCenterY);

    doc.selection = null;
    grp.selected = true;
}

main();
