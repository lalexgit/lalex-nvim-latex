var pdflatexexe = "pdflatex.exe";

var temppath = Folder.temp.fsName;
var idxTemp = temppath.indexOf("Temporary Internet Files");
if (idxTemp >= 0) temppath = temppath.substr(0, idxTemp + 4);

var lastcode = "$$";
var lastcodefile = new File(temppath + "\\latex2illustrator_lastcode.txt");
if (lastcodefile.exists) {
    lastcodefile.encoding = "UTF-8";
    if (lastcodefile.open("r")) {
        lastcode = lastcodefile.read();
        lastcodefile.close();
    }
}

var latexcode = prompt("Introducir código LaTeX", lastcode, "LaTeX");
if (latexcode !== null) {
    lastcodefile.encoding = "UTF-8";
    if (lastcodefile.open("w")) {
        lastcodefile.write(latexcode);
        lastcodefile.close();
    }

    var latexfile = new File(temppath + "\\latex2illustrator.tex");
    latexfile.encoding = "UTF-8";
    latexfile.open("w");
    latexfile.writeln("\\documentclass{standalone}");
    latexfile.writeln("\\usepackage[utf8]{inputenc}");
    latexfile.writeln("\\usepackage[T1]{fontenc}");
    latexfile.writeln("\\usepackage{amsmath,amsfonts,amssymb,amsthm,latexsym,cancel}");
    latexfile.writeln("\\usepackage{pdfpages}");
    latexfile.writeln("\\usepackage{tgtermes}");
    latexfile.writeln("\\usepackage{tikz}");
    latexfile.writeln("\\usetikzlibrary{arrows.meta}");
    latexfile.writeln("\\newcommand{\\grados}{^{\\circ}}");
    latexfile.writeln("\\newcommand{\\unit}[1]{\\mathrm{#1}}");
    latexfile.writeln("\\newcommand{\\vv}[1]{%");
    latexfile.writeln("    \\begin{tikzpicture}[baseline=(arg.base)]");
    latexfile.writeln("        \\node[inner xsep=0pt, inner ysep=1.5pt] (arg) {$#1$};");
    latexfile.writeln("        \\draw[-{Stealth[length=2.15pt, width=2pt]}] ([yshift=-0.2pt,xshift=0.75pt]arg.north west) -- ([yshift=-0.2pt,xshift=0pt]arg.north east) --++(0.5pt,0);");
    latexfile.writeln("    \\end{tikzpicture}%");
    latexfile.writeln("}");
    latexfile.writeln("\\begin{document}");
    latexfile.writeln("\\pagestyle{empty}");
    latexfile.writeln("\\small");
    latexfile.writeln(latexcode);
    latexfile.writeln("\\end{document}");
    latexfile.close();

    var pdffile = new File(temppath + "\\latex2illustrator.pdf");
    var outlinefile = new File(temppath + "\\latex2illustrator_out.pdf");
    if (pdffile.exists) pdffile.remove();
    if (outlinefile.exists) outlinefile.remove();

    var batchfile = new File(temppath + "\\latex2illustrator.bat");
    batchfile.open("w");
    batchfile.writeln("@echo off");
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

    // Espera controlada (máximo 15 s)
    var intentos = 0;
    while (batchfile.exists && intentos < 150) {
        $.sleep(100);
        intentos++;
    }

    var importFile = outlinefile.exists ? outlinefile : pdffile;
    if (importFile.exists) {
        var grp = app.activeDocument.activeLayer.groupItems.createFromFile(importFile);

        if (grp.pageItems.length === 1 && grp.pageItems[0].typename === "GroupItem") {
            var inner = grp.pageItems[0];
            for (var i = inner.pageItems.length; --i >= 0; ) {
                inner.pageItems[i].move(grp, ElementPlacement.PLACEATEND);
            }
        }
        for (var j = grp.pageItems.length; --j >= 0; ) {
            var item = grp.pageItems[j];
            if (item.typename === "PathItem" && !item.filled && !item.stroked) {
                item.remove();
            }
        }

        var viewCenter = app.activeDocument.activeView.centerPoint;
        var grpCenterX = grp.left + grp.width / 2;
        var grpCenterY = grp.top - grp.height / 2;
        grp.translate(viewCenter[0] - grpCenterX, viewCenter[1] - grpCenterY);
    } else {
        alert("No se pudo generar el PDF.\nRevisa el log en:\n" + temppath + "\\latex2illustrator.log");
    }
}