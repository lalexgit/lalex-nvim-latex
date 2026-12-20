//@target illustrator
// ============================================================================
// LALEX - Generador vectorial de simbolos estructurales
// ----------------------------------------------------------------------------
// Archivo > Secuencias de comandos > LALEX_Generar_Simbolos_Estructurales
//
// Crea un documento limpio, dibuja con geometria exacta (mm) todos los
// elementos que LALEX (HP Prime) representa en pantalla y los registra como
// simbolos en el panel Simbolos:
//   * Apoyos LALEX tipos 1-6: empotrado (horizontal y vertical), fijo, movil,
//     elastico lineal, elastico rotacional, empotramiento movil (patin /
//     guiado, horizontal y vertical) y asentamiento impuesto.
//   * Vinculos y liberaciones: nudo, rotula (M = 0), deslizadera (V = 0),
//     manguito telescopico (N = 0), resortes lineal y rotacional, brazo
//     rigido (EI = inf).
//   * Cargas: puntual, reaccion, momento horario y antihorario, distribuida
//     uniforme (modulo repetible), triangular, trapezoidal, temperatura,
//     error de fabrica, camion HL-93 y tandem HL-93.
//   * Resultados y referencias: signos (+) (-) de diagramas, burbuja de eje,
//     linea de corte A-A, quiebre de barra, sistemas X-Y y X-Y-Z, ejes locales
//     1-2-3 (colores LALEX), centro de masa CM, centro de rigidez CR, cota y
//     nivel.
//   * Notacion de los examenes (LALEX-doc/examenes): apoyos inclinados, en
//     muro y colgados, rodillos, patin contra muro, apoyos con resorte,
//     resortes biaxiales, giro impuesto; rotulas con resorte, resortes entre
//     barras y entre nudos, links LALEX, bielas, cruces sin conexion, nudo
//     rigido; cargas inclinadas, distribuidas local, axial, proyectada,
//     compuesta y lateral, temperatura uniforme y gradiente, error por
//     flexion, vector momento, torsor y redundantes X; GDL, numeracion de
//     barras y nudos, orientacion i-j, deformada, convencion de signos;
//     angulos, ejes entrante y saliente, cortes, cotas, centroide; columnas,
//     placas, porticos y diafragmas en planta, seccion b x h.
// Estilo editorial: trazo base 1 pt, achurados 0.5 pt a 45 grados, negro puro
// K100 y acentos discretos (colores de ejes y de diagramas de LALEX).
// Los apoyos, cargas y vinculos se registran con el punto de referencia en el
// nudo (un rectangulo invisible "ancla" centra el simbolo en el nudo).
//
// Estricto ECMAScript 3 (ExtendScript): solo var, function y bucles for.
// ============================================================================

(function () {

var MM = 2.834645669;          // pt por mm
var DEG = Math.PI / 180;

// ---------------------------------------------------------------- estilo
var W_BASE = 1.0;      // contornos, linea de tierra, resortes (pt)
var W_GRUESO = 1.5;    // empotramientos, linea de corte
var W_FLECHA = 0.75;   // vastago de flechas de carga
var W_FINO = 0.5;      // achurados, cotas, lineas guia
var FLECHA_L = 1.9;    // largo de la cabeza de flecha (mm)
var FLECHA_A = 1.3;    // ancho de la cabeza de flecha (mm)
var ACHURADO_PASO = 1.1;   // separacion del achurado (mm)
var ACHURADO_PROF = 1.8;   // profundidad de la banda achurada (mm)

var CELDA_W = 42;      // mm
var CELDA_H = 34;      // mm
var COLUMNAS = 6;
var MARGEN = 14;       // mm
var TITULO_H = 22;     // mm
var SECCION_H = 9;     // mm

var COL = {};          // colores (se crean en main)
var FUENTES = {};      // fuentes resueltas

// Transformacion activa: origen (mm, coordenadas del documento) y giro
var T = { ox: 0, oy: 0, c: 1, s: 0 };

function fijarT(oxmm, oymm, angGrados) {
    T.ox = oxmm;
    T.oy = oymm;
    T.c = Math.cos((angGrados || 0) * DEG);
    T.s = Math.sin((angGrados || 0) * DEG);
}

// Punto local (mm) -> punto del documento (pt)
function P(x, y) {
    return [(T.ox + x * T.c - y * T.s) * MM, (T.oy + x * T.s + y * T.c) * MM];
}

function cmyk(c, m, y, k) {
    var col = new CMYKColor();
    col.cyan = c;
    col.magenta = m;
    col.yellow = y;
    col.black = k;
    return col;
}

function fuente(nombres) {
    var i;
    for (i = 0; i < nombres.length; i++) {
        try {
            return app.textFonts.getByName(nombres[i]);
        } catch (e) {
            // probar la siguiente
        }
    }
    return null;
}

// ---------------------------------------------------------------- primitivas
function estiloTrazo(p, w, col, opc) {
    p.stroked = w > 0;
    if (w > 0) {
        p.strokeWidth = w;
        p.strokeColor = col;
        p.strokeCap = (opc && opc.redondo) ? StrokeCap.ROUNDENDCAP : StrokeCap.BUTTENDCAP;
        p.strokeJoin = (opc && opc.redondo) ? StrokeJoin.ROUNDENDJOIN : StrokeJoin.MITERENDJOIN;
        p.strokeMiterLimit = 4;
        if (opc && opc.trazos) {
            p.strokeDashes = opc.trazos;
        }
    }
}

function estiloRelleno(p, relleno) {
    p.filled = relleno !== null && relleno !== undefined;
    if (p.filled) {
        p.fillColor = relleno;
    }
}

// Polilinea abierta o cerrada; pts = [[x, y], ...] en mm locales
function linea(g, pts, w, col, opc) {
    var p = g.pathItems.add();
    var abs = [];
    var i;
    for (i = 0; i < pts.length; i++) {
        abs.push(P(pts[i][0], pts[i][1]));
    }
    p.setEntirePath(abs);
    p.closed = (opc && opc.cerrado) ? true : false;
    estiloRelleno(p, opc && opc.relleno ? opc.relleno : null);
    estiloTrazo(p, w, col, opc);
    return p;
}

function poligono(g, pts, relleno, w, col, opc) {
    var o = { cerrado: true, relleno: relleno };
    if (opc && opc.redondo) {
        o.redondo = true;
    }
    return linea(g, pts, w, col, o);
}

// Curva de Bezier: nodos = [[ax, ay, lx, ly, rx, ry], ...] en mm locales
function curva(g, nodos, cerrada, relleno, w, col, opc) {
    var p = g.pathItems.add();
    var i, n, pp;
    for (i = 0; i < nodos.length; i++) {
        n = nodos[i];
        pp = p.pathPoints.add();
        pp.anchor = P(n[0], n[1]);
        pp.leftDirection = P(n[2], n[3]);
        pp.rightDirection = P(n[4], n[5]);
        pp.pointType = PointType.SMOOTH;
    }
    p.closed = cerrada ? true : false;
    estiloRelleno(p, relleno);
    estiloTrazo(p, w, col, opc);
    return p;
}

// Nodos Bezier de un arco (grados, sentido segun el signo de a1 - a0)
function nodosArco(cx, cy, r, a0, a1) {
    var n = Math.max(1, Math.ceil(Math.abs(a1 - a0) / 90));
    var paso = (a1 - a0) / n;
    var k = 4 / 3 * Math.tan(paso * DEG / 4) * r;
    var nodos = [];
    var i, a, px, py, tx, ty;
    for (i = 0; i <= n; i++) {
        a = (a0 + paso * i) * DEG;
        px = cx + r * Math.cos(a);
        py = cy + r * Math.sin(a);
        tx = -Math.sin(a);
        ty = Math.cos(a);
        nodos.push([px, py, px - tx * k, py - ty * k, px + tx * k, py + ty * k]);
    }
    return nodos;
}

function circulo(g, cx, cy, r, relleno, w, col) {
    return curva(g, nodosArco(cx, cy, r, 0, 360).slice(0, 4), true, relleno, w, col, null);
}

// Cabeza de flecha cerrada con la punta en (x, y) y direccion (ux, uy)
function cabeza(g, x, y, ux, uy, col, largo, ancho) {
    var L = largo || FLECHA_L;
    var A = (ancho || FLECHA_A) / 2;
    var bx = x - ux * L;
    var by = y - uy * L;
    return poligono(g, [[x, y], [bx - uy * A, by + ux * A], [bx + uy * A, by - ux * A]], col, 0, col);
}

// Flecha recta de (x1, y1) a (x2, y2) con la punta en (x2, y2)
function flecha(g, x1, y1, x2, y2, col, w) {
    var dx = x2 - x1;
    var dy = y2 - y1;
    var L = Math.sqrt(dx * dx + dy * dy);
    var ux = dx / L;
    var uy = dy / L;
    var fin = Math.max(0, L - FLECHA_L * 0.85);
    linea(g, [[x1, y1], [x1 + ux * fin, y1 + uy * fin]], w || W_FLECHA, col, null);
    cabeza(g, x2, y2, ux, uy, col, null, null);
}

// Achurado a 45 grados recortado analiticamente al rectangulo local
function achurado(g, x1, y1, x2, y2, col, paso, angulo) {
    var a = (angulo === undefined ? 45 : angulo) * DEG;
    var dx = Math.cos(a);
    var dy = Math.sin(a);
    var nx = -dy;
    var ny = dx;
    var esq = [[x1, y1], [x2, y1], [x2, y2], [x1, y2]];
    var tmin = 1e9;
    var tmax = -1e9;
    var i, t, s0, s1, sa, sb, tmp;
    var h = paso || ACHURADO_PASO;
    for (i = 0; i < 4; i++) {
        t = esq[i][0] * nx + esq[i][1] * ny;
        tmin = Math.min(tmin, t);
        tmax = Math.max(tmax, t);
    }
    var t0 = Math.ceil(tmin / h) * h;
    for (t = t0; t <= tmax + 1e-9; t += h) {
        // Recta: (t*nx + s*dx, t*ny + s*dy); intervalo de s dentro del rectangulo
        s0 = -1e9;
        s1 = 1e9;
        if (Math.abs(dx) > 1e-12) {
            sa = (x1 - t * nx) / dx;
            sb = (x2 - t * nx) / dx;
            if (sa > sb) { tmp = sa; sa = sb; sb = tmp; }
            s0 = Math.max(s0, sa);
            s1 = Math.min(s1, sb);
        }
        if (Math.abs(dy) > 1e-12) {
            sa = (y1 - t * ny) / dy;
            sb = (y2 - t * ny) / dy;
            if (sa > sb) { tmp = sa; sa = sb; sb = tmp; }
            s0 = Math.max(s0, sa);
            s1 = Math.min(s1, sb);
        }
        if (s1 - s0 > 0.15) {
            linea(g, [[t * nx + s0 * dx, t * ny + s0 * dy], [t * nx + s1 * dx, t * ny + s1 * dy]], W_FINO, col, null);
        }
    }
}

// Linea de tierra (ancho total 2*semi) a la altura y, con achurado debajo
function tierra(g, semi, y) {
    achurado(g, -semi, y - ACHURADO_PROF, semi, y, COL.negro, null, 45);
    linea(g, [[-semi, y], [semi, y]], W_BASE, COL.negro, null);
}

// Texto puntual; posicion local (mm) en la linea base
function texto(g, cadena, x, y, tam, just, col, tipo, subindices) {
    var tf = g.textFrames.pointText(P(x, y));
    var i;
    tf.contents = cadena;
    tf.textRange.characterAttributes.size = tam;
    tf.textRange.characterAttributes.fillColor = col || COL.negro;
    if (FUENTES[tipo || "rotulo"] !== null) {
        tf.textRange.characterAttributes.textFont = FUENTES[tipo || "rotulo"];
    }
    tf.textRange.paragraphAttributes.justification = just || Justification.CENTER;
    if (subindices) {
        for (i = 0; i < subindices.length; i++) {
            tf.textRange.characters[subindices[i]].characterAttributes.baselinePosition = FontBaselineOption.SUBSCRIPT;
        }
    }
    return tf;
}

// Rectangulo invisible simetrico respecto del nudo: el centro del simbolo
// (punto de referencia) cae exactamente en el nudo
function ancla(g, semiX, semiY) {
    var p = linea(g, [[-semiX, -semiY], [semiX, -semiY], [semiX, semiY], [-semiX, semiY]], 0, null, { cerrado: true });
    p.filled = false;
    p.stroked = false;
    p.name = "ancla (referencia en el nudo)";
    return p;
}

// ---------------------------------------------------------------- simbolos
// Cada funcion dibuja en coordenadas locales (mm) con el nudo en (0, 0).

var TRI_LADO = 6;
var TRI_H = TRI_LADO * Math.sqrt(3) / 2;

function triangulo(g, conPasador) {
    poligono(g, [[0, 0], [-TRI_LADO / 2, -TRI_H], [TRI_LADO / 2, -TRI_H]], COL.blanco, W_BASE, COL.negro);
    if (conPasador) {
        circulo(g, 0, 0, 0.55, COL.blanco, 0.75, COL.negro);
    }
}

function sApoyoFijo(g, sinAncla) {
    tierra(g, 4.6, -TRI_H);
    triangulo(g, true);
    if (!sinAncla) {
        ancla(g, 5, TRI_H + ACHURADO_PROF + 0.3);
    }
}

function sApoyoMovil(g, sinAncla) {
    var r = 0.75;
    var yT = -TRI_H - 2 * r;
    tierra(g, 4.6, yT);
    circulo(g, -1.5, -TRI_H - r, r, COL.blanco, 0.75, COL.negro);
    circulo(g, 1.5, -TRI_H - r, r, COL.blanco, 0.75, COL.negro);
    triangulo(g, true);
    if (!sinAncla) {
        ancla(g, 5, -yT + ACHURADO_PROF + 0.3);
    }
}

function sEmpotradoH(g) {
    achurado(g, -5, -ACHURADO_PROF, 5, 0, COL.negro, null, 45);
    linea(g, [[-5, 0], [5, 0]], W_GRUESO, COL.negro, null);
    ancla(g, 5.2, ACHURADO_PROF + 0.3);
}

function sEmpotradoV(g) {
    achurado(g, -ACHURADO_PROF, -5, 0, 5, COL.negro, null, 45);
    linea(g, [[0, -5], [0, 5]], W_GRUESO, COL.negro, null);
    ancla(g, ACHURADO_PROF + 0.3, 5.2);
}

// Empotramiento movil (LALEX tipo 6): placa sobre rodillos; impide el giro y
// el desplazamiento normal, permite el deslizamiento paralelo a la guia
function sPatin(g) {
    var r = 0.7;
    var hPlaca = 1.3;
    var yT = -hPlaca - 2 * r;
    tierra(g, 4.8, yT);
    circulo(g, -2.4, -hPlaca - r, r, COL.blanco, 0.75, COL.negro);
    circulo(g, 0, -hPlaca - r, r, COL.blanco, 0.75, COL.negro);
    circulo(g, 2.4, -hPlaca - r, r, COL.blanco, 0.75, COL.negro);
    poligono(g, [[-4, 0], [4, 0], [4, -hPlaca], [-4, -hPlaca]], COL.gris20, W_BASE, COL.negro);
    ancla(g, 5, -yT + ACHURADO_PROF + 0.3);
}

// Zigzag de resorte entre (x1, y1) y (x2, y2): tramos rectos + n medias ondas
function zigzag(g, x1, y1, x2, y2, n, amp, recto, w, col) {
    var dx = x2 - x1;
    var dy = y2 - y1;
    var L = Math.sqrt(dx * dx + dy * dy);
    var ux = dx / L;
    var uy = dy / L;
    var nx = -uy;
    var ny = ux;
    var cuerpo = L - 2 * recto;
    var paso = cuerpo / n;
    var pts = [[x1, y1], [x1 + ux * recto, y1 + uy * recto]];
    var i, s, lado;
    for (i = 0; i < n; i++) {
        s = recto + paso * (i + 0.5);
        lado = (i % 2 === 0) ? 1 : -1;
        pts.push([x1 + ux * s + nx * amp * lado, y1 + uy * s + ny * amp * lado]);
    }
    pts.push([x2 - ux * recto, y2 - uy * recto]);
    pts.push([x2, y2]);
    linea(g, pts, w || W_BASE, col || COL.negro, null);
}

function sApoyoElasticoLineal(g) {
    var yT = -10;
    tierra(g, 4, yT);
    zigzag(g, 0, 0, 0, yT, 7, 1.3, 1.4, W_BASE);
    circulo(g, 0, 0, 0.45, COL.negro, 0, COL.negro);
    ancla(g, 4.5, -yT + ACHURADO_PROF + 0.3);
}

// Espiral de Arquimedes r = r0 + b*theta como Bezier (8 tramos por vuelta)
function nodosEspiral(r0, r1, vueltas, a0) {
    var tot = vueltas * 2 * Math.PI;
    var b = (r1 - r0) / tot;
    var n = Math.ceil(vueltas * 8);
    var h = tot / n;
    var nodos = [];
    var i, th, r, ca, sa, px, py, dxd, dyd;
    for (i = 0; i <= n; i++) {
        th = h * i;
        r = r0 + b * th;
        ca = Math.cos(th + a0);
        sa = Math.sin(th + a0);
        px = r * ca;
        py = r * sa;
        dxd = b * ca - r * sa;
        dyd = b * sa + r * ca;
        nodos.push([px, py, px - dxd * h / 3, py - dyd * h / 3, px + dxd * h / 3, py + dyd * h / 3]);
    }
    return nodos;
}

function espiral(g, rExt, vueltas, aInicio, col) {
    var nodos = nodosEspiral(0.45, rExt, vueltas, aInicio);
    curva(g, nodos, false, null, W_BASE, col || COL.negro, null);
    return nodos[nodos.length - 1];
}

function sApoyoElasticoRotacional(g) {
    var yT = -6.5;
    // 2.75 vueltas desde 90 grados: el extremo exterior queda abajo
    var fin = espiral(g, 3.2, 2.75, 90 * DEG);
    linea(g, [[fin[0], fin[1]], [fin[0], yT]], W_BASE, COL.negro, null);
    tierra(g, 4, yT);
    circulo(g, 0, 0, 0.55, COL.negro, 0, COL.negro);
    ancla(g, 4.5, -yT + ACHURADO_PROF + 0.3);
}

function sAsentamiento(g) {
    // Apoyo original en trazo discontinuo gris y desplazamiento impuesto delta
    poligono(g, [[0, 0], [-TRI_LADO / 2, -TRI_H], [TRI_LADO / 2, -TRI_H]], null, W_FINO, COL.gris55, { redondo: false });
    linea(g, [[-4, -TRI_H], [4, -TRI_H]], W_FINO, COL.gris55, { trazos: [1.5, 1] });
    flecha(g, 5.2, 0, 5.2, -4.2, COL.gris55, W_FINO);
    texto(g, "\u03b4", 6.4, -3.2, 9, Justification.LEFT, COL.gris55, "mate", null);
    circulo(g, 0, 0, 0.55, COL.negro, 0, COL.negro);
    ancla(g, 9.5, TRI_H + 0.3);
}

function sNudo(g) {
    circulo(g, 0, 0, 0.6, COL.negro, 0, COL.negro);
}

function sRotula(g) {
    circulo(g, 0, 0, 0.9, COL.blanco, W_BASE, COL.negro);
}

// Liberacion de cortante (LALEX: deslizadera transversal con dos rodillos)
function sDeslizadera(g) {
    poligono(g, [[-0.8, -2], [0.8, -2], [0.8, 2], [-0.8, 2]], COL.blanco, 0.75, COL.negro);
    circulo(g, 0, 1, 0.42, COL.blanco, 0.5, COL.negro);
    circulo(g, 0, -1, 0.42, COL.blanco, 0.5, COL.negro);
    ancla(g, 2.2, 2.2);
}

// Liberacion axial (LALEX: manguito telescopico)
function sManguito(g) {
    poligono(g, [[-1.6, -0.8], [1.6, -0.8], [1.6, 0.8], [-1.6, 0.8]], COL.blanco, 0, COL.negro);
    linea(g, [[-1.6, 0.8], [1.6, 0.8], [1.6, -0.8], [-1.6, -0.8]], 0.75, COL.negro, null);
    linea(g, [[-4.5, 0], [0.6, 0]], W_BASE, COL.negro, null);
    linea(g, [[1.6, 0], [4.5, 0]], W_BASE, COL.negro, null);
    ancla(g, 4.5, 1);
}

function sResorteLineal(g) {
    zigzag(g, -8, 0, 8, 0, 8, 1.3, 2, W_BASE);
}

function sResorteRotacional(g) {
    // 2.5 vueltas desde 0 grados: el extremo exterior queda a la izquierda
    var fin = espiral(g, 3.2, 2.5, 0);
    linea(g, [[-8, 0], [fin[0], fin[1]]], W_BASE, COL.negro, null);
    linea(g, [[0, 0], [8, 0]], W_BASE, COL.negro, null);
    circulo(g, 0, 0, 0.6, COL.blanco, 0.75, COL.negro);
}

function sBrazoRigido(g) {
    poligono(g, [[-10, -0.75], [10, -0.75], [10, 0.75], [-10, 0.75]], COL.gris20, W_BASE, COL.negro);
    achurado(g, -10, -0.75, 10, 0.75, COL.gris55, 1.4, 45);
    linea(g, [[-10, -0.75], [10, -0.75], [10, 0.75], [-10, 0.75]], W_BASE, COL.negro, { cerrado: true });
}

function sCargaPuntual(g) {
    flecha(g, 0, 12, 0, 0, COL.negro, W_FLECHA);
    ancla(g, 1.2, 12);
}

function sReaccion(g) {
    // Flecha hacia el nudo desde abajo con doble trazo transversal
    flecha(g, 0, -12, 0, 0, COL.negro, W_FLECHA);
    linea(g, [[-1, -7.3], [1, -6.3]], W_FINO, COL.negro, null);
    linea(g, [[-1, -8.1], [1, -7.1]], W_FINO, COL.negro, null);
    ancla(g, 1.2, 12);
}

function momento(g, horario) {
    var r = 4;
    var barrido = 240;
    var a0 = horario ? 210 : -30;
    var a1 = horario ? a0 - barrido : a0 + barrido;
    var dirSigno = horario ? -1 : 1;
    // El arco termina antes de la punta para alojar la cabeza
    var recorte = (FLECHA_L * 0.85 / r) / DEG;
    var aFin = a1 - dirSigno * recorte;
    curva(g, nodosArco(0, 0, r, a0, aFin), false, null, W_FLECHA, COL.negro, null);
    var at = a1 * DEG;
    var tx = -Math.sin(at) * dirSigno;
    var ty = Math.cos(at) * dirSigno;
    // Punta sobre el arco y direccion de la cuerda final (cabeza bien asentada)
    var px = r * Math.cos(at);
    var py = r * Math.sin(at);
    var ab = (a1 - dirSigno * (FLECHA_L / r) / DEG) * DEG;
    var bx = r * Math.cos(ab);
    var by = r * Math.sin(ab);
    var cx = px - bx;
    var cy = py - by;
    var cl = Math.sqrt(cx * cx + cy * cy);
    if (cl < 1e-9) {
        cx = tx;
        cy = ty;
        cl = 1;
    }
    cabeza(g, px, py, cx / cl, cy / cl, COL.negro, null, null);
    circulo(g, 0, 0, 0.45, COL.negro, 0, COL.negro);
    ancla(g, r + 1, r + 1);
}

function sMomentoHorario(g) {
    momento(g, true);
}

function sMomentoAntihorario(g) {
    momento(g, false);
}

// Carga distribuida de x0 a x1 con intensidades q0, q1 (mm de altura);
// flechas en xs[]; las de altura menor que la cabeza se omiten
function distribuida(g, x0, x1, q0, q1, xs) {
    var i, q;
    linea(g, [[x0, q0], [x1, q1]], W_FLECHA, COL.negro, null);
    if (q0 > 0.01) {
        linea(g, [[x0, 0], [x0, q0]], W_FINO, COL.negro, null);
    }
    if (q1 > 0.01) {
        linea(g, [[x1, 0], [x1, q1]], W_FINO, COL.negro, null);
    }
    for (i = 0; i < xs.length; i++) {
        q = q0 + (q1 - q0) * (xs[i] - x0) / (x1 - x0);
        if (q >= FLECHA_L * 1.25) {
            flecha(g, xs[i], q, xs[i], 0, COL.negro, W_FLECHA);
        }
    }
}

// Modulo repetible: 5 flechas a 4 mm con medio paso en los extremos, de modo
// que al alinear modulos contiguos el paso se mantiene constante
function sDistribuidaUniforme(g) {
    var q = 7;
    var xs = [-8, -4, 0, 4, 8];
    var i;
    linea(g, [[-10, q], [10, q]], W_FLECHA, COL.negro, null);
    for (i = 0; i < xs.length; i++) {
        flecha(g, xs[i], q, xs[i], 0, COL.negro, W_FLECHA);
    }
}

function sDistribuidaTriangular(g) {
    distribuida(g, -12, 12, 0, 8, [-9, -6, -3, 0, 3, 6, 9, 12]);
}

function sDistribuidaTrapezoidal(g) {
    distribuida(g, -12, 12, 3, 8, [-12, -9, -6, -3, 0, 3, 6, 9, 12]);
}

// Gradiente termico (LALEX: llama superior Ts e inferior Ti sobre la barra)
function sTemperatura(g) {
    linea(g, [[-10, 0], [10, 0]], W_BASE, COL.gris55, { trazos: [2, 1] });
    poligono(g, [[0, 0.6], [-1.6, 4.2], [1.6, 4.2]], COL.calor, 0, COL.calor);
    poligono(g, [[0, -0.6], [-1.6, -4.2], [1.6, -4.2]], COL.frio, 0, COL.frio);
    texto(g, "Ts", 2.4, 2.4, 8, Justification.LEFT, COL.negro, "mate", [1]);
    texto(g, "Ti", 2.4, -3.6, 8, Justification.LEFT, COL.negro, "mate", [1]);
}

// Error de fabrica / defecto de montaje (LALEX: Delta L, Delta v, theta0)
function sErrorFabrica(g) {
    linea(g, [[-10, 0], [-1.2, 0]], W_BASE, COL.negro, null);
    linea(g, [[1.2, 0], [10, 0]], W_BASE, COL.negro, null);
    linea(g, [[-1.2, -1.6], [-1.2, 1.6]], W_FINO, COL.negro, null);
    linea(g, [[1.2, -1.6], [1.2, 1.6]], W_FINO, COL.negro, null);
    cabeza(g, -1.2, 2.6, -1, 0, COL.negro, 1.3, 0.9);
    cabeza(g, 1.2, 2.6, 1, 0, COL.negro, 1.3, 0.9);
    linea(g, [[-1.2, 2.6], [1.2, 2.6]], W_FINO, COL.negro, null);
    texto(g, "\u0394L", 0, 4.2, 8, Justification.CENTER, COL.negro, "mate", null);
}

// Ejes de carga a escala (mm por metro) con alturas proporcionales a la carga
function trenDeCargas(g, posiciones, cargas, etiquetas, cotas, escalaH) {
    var i, h;
    var xc = (posiciones[0] + posiciones[posiciones.length - 1]) / 2;
    var yCota = -3.2;
    var hMax = 0;
    for (i = 0; i < posiciones.length; i++) {
        h = Math.max(4, cargas[i] * escalaH);
        hMax = Math.max(hMax, h);
        flecha(g, posiciones[i] - xc, h, posiciones[i] - xc, 0, COL.negro, W_FLECHA);
        if (etiquetas.length === posiciones.length) {
            texto(g, etiquetas[i], posiciones[i] - xc, h + 1.3, 6.5, Justification.CENTER, COL.negro, "rotulo", null);
        }
    }
    if (etiquetas.length === 1) {
        // Ejes muy juntos: una sola etiqueta centrada
        texto(g, etiquetas[0], 0, hMax + 1.3, 6.5, Justification.CENTER, COL.negro, "rotulo", null);
    }
    linea(g, [[posiciones[0] - xc - 2, 0], [posiciones[posiciones.length - 1] - xc + 2, 0]], W_FINO, COL.gris55, null);
    for (i = 0; i < posiciones.length - 1; i++) {
        cota(g, posiciones[i] - xc, posiciones[i + 1] - xc, yCota, cotas[i], 6);
    }
}

function sCamionHL93(g) {
    // HL-93K (AASHTO LRFD 3.6.1.2.2): 35 + 145 + 145 kN a 4.30 m y 4.30-9.00 m
    trenDeCargas(g, [0, 21.5, 43], [35, 145, 145], ["35 kN", "145 kN", "145 kN"], ["4.30 m", "4.30\u20139.00 m"], 0.075);
}

function sTandemHL93(g) {
    // Tandem de diseno (AASHTO LRFD 3.6.1.2.3): 2 x 110 kN a 1.20 m
    trenDeCargas(g, [0, 6], [110, 110], ["2 \u00d7 110 kN"], ["1.20 m"], 0.075);
}

function signo(g, positivo) {
    circulo(g, 0, 0, 1.7, positivo ? COL.diagPos : COL.diagNeg, W_FINO, COL.negro);
    linea(g, [[-0.9, 0], [0.9, 0]], 0.75, COL.negro, null);
    if (positivo) {
        linea(g, [[0, -0.9], [0, 0.9]], 0.75, COL.negro, null);
    }
}

function sSignoPositivo(g) {
    signo(g, true);
}

function sSignoNegativo(g) {
    signo(g, false);
}

function sBurbujaEje(g) {
    linea(g, [[0, -3.5], [0, -11]], W_FINO, COL.gris55, { trazos: [5, 1.2, 0.8, 1.2] });
    circulo(g, 0, 0, 3.5, COL.blanco, 0.75, COL.negro);
    texto(g, "A", 0, -1.25, 10, Justification.CENTER, COL.negro, "rotulo", null);
}

function sLineaCorte(g) {
    linea(g, [[-12, 0], [12, 0]], W_FINO, COL.gris55, { trazos: [5, 1.2, 0.8, 1.2] });
    linea(g, [[-16, 0], [-12, 0]], W_GRUESO, COL.negro, null);
    linea(g, [[12, 0], [16, 0]], W_GRUESO, COL.negro, null);
    flecha(g, -16, 0, -16, -4.5, COL.negro, W_FLECHA);
    flecha(g, 16, 0, 16, -4.5, COL.negro, W_FLECHA);
    texto(g, "A", -17.6, 1.2, 9, Justification.RIGHT, COL.negro, "rotulo", null);
    texto(g, "A", 17.6, 1.2, 9, Justification.LEFT, COL.negro, "rotulo", null);
}

function sQuiebre(g) {
    linea(g, [[-10, 0], [-1.2, 0], [-0.45, 2.4], [0.45, -2.4], [1.2, 0], [10, 0]], W_BASE, COL.negro, null);
}

function ejes2D(g, etqX, etqY, colX, colY) {
    flecha(g, 0, 0, 11, 0, colX, W_FLECHA);
    flecha(g, 0, 0, 0, 11, colY, W_FLECHA);
    texto(g, etqX, 12, -1, 9, Justification.LEFT, colX, "mate", null);
    texto(g, etqY, -1.2, 11, 9, Justification.RIGHT, colY, "mate", null);
}

function sSistemaXY(g) {
    ejes2D(g, "X", "Y", COL.negro, COL.negro);
    circulo(g, 0, 0, 0.55, COL.blanco, 0.75, COL.negro);
}

function sSistemaXYZ(g) {
    // Isometrico dextrogiro: X abajo-izquierda, Y abajo-derecha, Z vertical
    var c30 = Math.cos(30 * DEG) * 10;
    var s30 = Math.sin(30 * DEG) * 10;
    flecha(g, 0, 0, -c30, -s30, COL.negro, W_FLECHA);
    flecha(g, 0, 0, c30, -s30, COL.negro, W_FLECHA);
    flecha(g, 0, 0, 0, 11, COL.negro, W_FLECHA);
    texto(g, "X", -c30 - 1.2, -s30 - 3, 9, Justification.CENTER, COL.negro, "mate", null);
    texto(g, "Y", c30 + 1.2, -s30 - 3, 9, Justification.CENTER, COL.negro, "mate", null);
    texto(g, "Z", 1.4, 10.4, 9, Justification.LEFT, COL.negro, "mate", null);
    circulo(g, 0, 0, 0.55, COL.blanco, 0.75, COL.negro);
}

// Ejes locales de barra (LALEX: 1 rojo i->j, 2 verde, 3 azul = 1 x 2 saliente)
function sEjesLocales(g) {
    ejes2D(g, "1", "2", COL.eje1, COL.eje2);
    circulo(g, 0, 0, 1.3, COL.blanco, 0.75, COL.eje3);
    circulo(g, 0, 0, 0.4, COL.eje3, 0, COL.eje3);
    texto(g, "3", -1.6, -3, 9, Justification.RIGHT, COL.eje3, "mate", null);
}

// Sector circular: anula los manejadores exteriores para que los radios
// (centro -> arco -> centro) queden rectos
function cuna(nodos) {
    var a = nodos[0];
    var b = nodos[nodos.length - 1];
    nodos[0] = [a[0], a[1], a[0], a[1], a[4], a[5]];
    nodos[nodos.length - 1] = [b[0], b[1], b[2], b[3], b[0], b[1]];
    return nodos;
}

// Centro de masa: circulo con cuadrantes alternos negros
function sCentroMasa(g) {
    var r = 2;
    var n1 = cuna(nodosArco(0, 0, r, 0, 90));
    var n3 = cuna(nodosArco(0, 0, r, 180, 270));
    curva(g, [[0, 0, 0, 0, 0, 0]].concat(n1), true, COL.negro, 0, COL.negro, null);
    curva(g, [[0, 0, 0, 0, 0, 0]].concat(n3), true, COL.negro, 0, COL.negro, null);
    circulo(g, 0, 0, r, null, 0.75, COL.negro);
    texto(g, "CM", 2.6, 1.2, 6, Justification.LEFT, COL.negro, "rotulo", null);
}

// Centro de rigidez: circulo con cruz que sobresale
function sCentroRigidez(g) {
    circulo(g, 0, 0, 2, COL.blanco, 0.75, COL.negro);
    linea(g, [[-3.2, 0], [3.2, 0]], W_FINO, COL.negro, null);
    linea(g, [[0, -3.2], [0, 3.2]], W_FINO, COL.negro, null);
    texto(g, "CR", 3.4, 1.2, 6, Justification.LEFT, COL.negro, "rotulo", null);
}

// Cota horizontal con trazos oblicuos de arquitectura
function cota(g, x0, x1, y, etiqueta, tam) {
    linea(g, [[x0, y + 1.5], [x0, y - 1]], W_FINO * 0.7, COL.negro, null);
    linea(g, [[x1, y + 1.5], [x1, y - 1]], W_FINO * 0.7, COL.negro, null);
    linea(g, [[x0 - 1, y], [x1 + 1, y]], W_FINO, COL.negro, null);
    linea(g, [[x0 - 0.7, y - 0.7], [x0 + 0.7, y + 0.7]], W_BASE, COL.negro, null);
    linea(g, [[x1 - 0.7, y - 0.7], [x1 + 0.7, y + 0.7]], W_BASE, COL.negro, null);
    texto(g, etiqueta, (x0 + x1) / 2, y - 2.6, tam, Justification.CENTER, COL.negro, "rotulo", null);
}

function sCota(g) {
    cota(g, -15, 15, 0, "L", 8);
}

function sNivel(g) {
    linea(g, [[-6, 0], [14, 0]], W_FINO, COL.negro, null);
    poligono(g, [[0, 0], [-1.6, 2.6], [1.6, 2.6]], COL.blanco, 0.75, COL.negro);
    poligono(g, [[0, 0], [-0.8, 1.3], [0.8, 1.3]], COL.negro, 0, COL.negro);
    texto(g, "N +0.00", 2.4, 1.2, 7, Justification.LEFT, COL.negro, "rotulo", null);
}

// ============================================================================
// Notacion de los examenes (LALEX-doc/examenes: UNASAM AE1/AE2 y LALEX 01-02)
// ============================================================================

// ---------------------------------------------------------------- auxiliares
// Dibuja fn() en un marco local girado ang grados alrededor de (x, y)
function conGiro(x, y, ang, fn) {
    var o = { ox: T.ox, oy: T.oy, c: T.c, s: T.s };
    var p = P(x, y);
    var a = Math.atan2(o.s, o.c) + ang * DEG;
    T.ox = p[0] / MM;
    T.oy = p[1] / MM;
    T.c = Math.cos(a);
    T.s = Math.sin(a);
    try {
        fn();
    } finally {
        T.ox = o.ox;
        T.oy = o.oy;
        T.c = o.c;
        T.s = o.s;
    }
}

function punto(g, x, y, r) {
    return circulo(g, x, y, r, COL.negro, 0, COL.negro);
}

// Curva suave por los puntos dados (Catmull-Rom convertida a Bezier)
function suave(g, pts, w, col, opc) {
    var nodos = [];
    var i, a, b, tx, ty;
    for (i = 0; i < pts.length; i++) {
        a = pts[i > 0 ? i - 1 : i];
        b = pts[i < pts.length - 1 ? i + 1 : i];
        tx = (b[0] - a[0]) / 6;
        ty = (b[1] - a[1]) / 6;
        nodos.push([pts[i][0], pts[i][1], pts[i][0] - tx, pts[i][1] - ty, pts[i][0] + tx, pts[i][1] + ty]);
    }
    return curva(g, nodos, false, null, w, col, opc);
}

// Resorte rotacional de lazo (trocoide prolata) entre (x1, y1) y (x2, y2):
// sale y llega tangente a la recta 1 -> 2 y forma un lazo a su izquierda.
// alto = b / a (mayor que 1); el lazo crece con alto.
function lazo(g, x1, y1, x2, y2, alto, col) {
    var dx = x2 - x1;
    var dy = y2 - y1;
    var L = Math.sqrt(dx * dx + dy * dy);
    var ux = dx / L;
    var uy = dy / L;
    var mx = (x1 + x2) / 2;
    var my = (y1 + y2) / 2;
    var a = L / (2 * Math.PI);
    var b = a * (alto || 2.3);
    var pts = [];
    var n = 32;
    var i, th, u, v;
    for (i = 0; i <= n; i++) {
        th = -Math.PI + 2 * Math.PI * i / n;
        u = a * th - b * Math.sin(th);
        v = b * (1 + Math.cos(th));
        pts.push([mx + ux * u - uy * v, my + uy * u + ux * v]);
    }
    return suave(g, pts, W_BASE, col || COL.negro, null);
}

// Muro vertical en x (alto 2*semi) con achurado hacia lado (-1 izq, 1 der)
function muro(g, x, semi, lado) {
    if (lado < 0) {
        achurado(g, x - ACHURADO_PROF, -semi, x, semi, COL.negro, null, 45);
    } else {
        achurado(g, x, -semi, x + ACHURADO_PROF, semi, COL.negro, null, 45);
    }
    linea(g, [[x, -semi], [x, semi]], W_BASE, COL.negro, null);
}

// Arco de (cx, cy) radio r de a0 a a1 (grados) con cabeza de flecha en a1
function arcoFlecha(g, cx, cy, r, a0, a1, col, w) {
    var dir = a1 > a0 ? 1 : -1;
    var recorte = (FLECHA_L * 0.85 / r) / DEG;
    curva(g, nodosArco(cx, cy, r, a0, a1 - dir * recorte), false, null, w || W_FLECHA, col, null);
    var at = a1 * DEG;
    var ab = (a1 - dir * (FLECHA_L / r) / DEG) * DEG;
    var px = cx + r * Math.cos(at);
    var py = cy + r * Math.sin(at);
    var ux = px - (cx + r * Math.cos(ab));
    var uy = py - (cy + r * Math.sin(ab));
    var l = Math.sqrt(ux * ux + uy * uy);
    cabeza(g, px, py, ux / l, uy / l, col, null, null);
}

// Flecha con doble cabeza (vector momento / giro en parrillas)
function flechaDoble(g, x1, y1, x2, y2, col, w) {
    var dx = x2 - x1;
    var dy = y2 - y1;
    var L = Math.sqrt(dx * dx + dy * dy);
    flecha(g, x1, y1, x2, y2, col, w);
    cabeza(g, x2 - dx / L * FLECHA_L * 0.9, y2 - dy / L * FLECHA_L * 0.9, dx / L, dy / L, col, null, null);
}

// Texto centrado dentro de un circulo o un cuadrado de semilado r
function enMarco(g, txt, cuadro, col, r, tam) {
    if (cuadro) {
        poligono(g, [[-r, -r], [r, -r], [r, r], [-r, r]], COL.blanco, 0.75, col);
    } else {
        circulo(g, 0, 0, r, COL.blanco, 0.75, col);
    }
    texto(g, txt, 0, -tam * 0.125, tam, Justification.CENTER, col, "rotulo", null);
}

// ---------------------------------------------------------------- apoyos
// Apoyo sobre superficie inclinada ang grados, con arco de angulo theta
function apoyoInclinado(g, fn, yBase, ang, semiY) {
    var c = Math.cos(ang * DEG);
    var s = Math.sin(ang * DEG);
    var lx = -4.6 * c - yBase * s;
    var ly = -4.6 * s + yBase * c;
    conGiro(0, 0, ang, function () {
        fn(g, true);
    });
    linea(g, [[lx, ly], [lx + 10, ly]], W_FINO, COL.gris55, { trazos: [1.5, 1] });
    curva(g, nodosArco(lx, ly, 6, 0, ang), false, null, W_FINO, COL.negro, null);
    texto(g, "\u03b8", lx + 7.2 * Math.cos(ang / 2 * DEG), ly + 7.2 * Math.sin(ang / 2 * DEG) - 1.1,
          8, Justification.LEFT, COL.negro, "mate", null);
    ancla(g, 9.5, semiY);
}

function sApoyoFijoInclinado(g) {
    apoyoInclinado(g, sApoyoFijo, -TRI_H, 30, 9.5);
}

function sApoyoMovilInclinado(g) {
    apoyoInclinado(g, sApoyoMovil, -TRI_H - 1.5, 30, 10.5);
}

// Rodillo de un solo circulo grande, sin triangulo
function sRodilloSimple(g) {
    var r = 2;
    tierra(g, 4, -2 * r);
    circulo(g, 0, -r, r, COL.blanco, W_BASE, COL.negro);
    punto(g, 0, 0, 0.55);
    ancla(g, 4.5, 2 * r + ACHURADO_PROF + 0.3);
}

// Placa sobre una fila de rodillos, sin triangulo
function sApoyoRodillos(g) {
    var r = 0.9;
    tierra(g, 4.6, -2 * r);
    circulo(g, -2.2, -r, r, COL.blanco, 0.75, COL.negro);
    circulo(g, 0, -r, r, COL.blanco, 0.75, COL.negro);
    circulo(g, 2.2, -r, r, COL.blanco, 0.75, COL.negro);
    linea(g, [[-3.4, 0], [3.4, 0]], W_BASE, COL.negro, null);
    punto(g, 0, 0, 0.55);
    ancla(g, 5, 2 * r + ACHURADO_PROF + 0.3);
}

// Empotramiento movil UNASAM: placa soldada a la barra, rodillos y muro
// (impide el giro y el desplazamiento horizontal; desliza en vertical)
function sPatinMuro(g, sinAncla) {
    var r = 0.7;
    var xc = -1.45;
    var xm = xc - r;
    muro(g, xm, 4.2, -1);
    circulo(g, xc, 2.4, r, COL.blanco, 0.75, COL.negro);
    circulo(g, xc, 0, r, COL.blanco, 0.75, COL.negro);
    circulo(g, xc, -2.4, r, COL.blanco, 0.75, COL.negro);
    linea(g, [[0, -3.6], [0, 3.6]], W_GRUESO * 1.4, COL.negro, null);
    if (!sinAncla) {
        ancla(g, -xm + ACHURADO_PROF + 0.3, 4.5);
    }
}

function sPatinMuroResorte(g) {
    var yT = -8.5;
    sPatinMuro(g, true);
    zigzag(g, 0, -3.6, 0, yT, 4, 1.1, 0.7, W_BASE);
    tierra(g, 3, yT);
    ancla(g, 4.3, -yT + ACHURADO_PROF + 0.3);
}

// Apoyo movil con resorte horizontal a un muro
function sMovilResorte(g) {
    var xm = -11;
    sApoyoMovil(g, true);
    zigzag(g, 0, 0, xm, 0, 6, 1.1, 1.6, W_BASE);
    muro(g, xm, 3, -1);
    ancla(g, -xm + ACHURADO_PROF + 0.3, TRI_H + 1.5 + ACHURADO_PROF + 0.3);
}

// Resortes de traslacion kx y ky en el mismo nudo
function sResortesBiaxiales(g) {
    zigzag(g, 0, 0, 0, -10, 6, 1.1, 1.4, W_BASE);
    tierra(g, 3.5, -10);
    zigzag(g, 0, 0, -10, 0, 6, 1.1, 1.4, W_BASE);
    muro(g, -10, 3.5, -1);
    texto(g, "ky", 1.9, -6.2, 7, Justification.LEFT, COL.negro, "mate", [1]);
    texto(g, "kx", -5.2, 2.2, 7, Justification.CENTER, COL.negro, "mate", [1]);
    punto(g, 0, 0, 0.55);
    ancla(g, 12.1, 12.1);
}

// Apoyo articulado con resorte rotacional (k theta) en el pasador
function sFijoResorteRotacional(g) {
    tierra(g, 4.6, -TRI_H);
    triangulo(g, false);
    espiral(g, 2.4, 1.75, 90 * DEG, null);
    punto(g, 0, 0, 0.5);
    texto(g, "k\u03b8", 3.2, 1.4, 7, Justification.LEFT, COL.negro, "mate", null);
    ancla(g, 7, TRI_H + ACHURADO_PROF + 0.3);
}

// Giro impuesto phi en un apoyo: referencia, posicion girada y arco
function sGiroImpuesto(g) {
    var a = 22;
    linea(g, [[0, 0], [10, 0]], W_FINO, COL.gris55, { trazos: [1.5, 1] });
    linea(g, [[0, 0], [10 * Math.cos(a * DEG), 10 * Math.sin(a * DEG)]], W_FINO, COL.negro, null);
    arcoFlecha(g, 0, 0, 7, 0, a, COL.negro, W_FINO);
    texto(g, "\u03c6", 10.4, 1.2, 9, Justification.LEFT, COL.negro, "mate", null);
    punto(g, 0, 0, 0.55);
    ancla(g, 13, 4.5);
}

// Asentamiento acotado (notacion UNASAM): cota vertical Delta junto al apoyo
function sAsentamientoCota(g) {
    var d = 4.5;
    punto(g, 0, 0, 0.55);
    linea(g, [[1.4, 0], [7.4, 0]], W_FINO * 0.7, COL.negro, null);
    linea(g, [[1.4, -d], [7.4, -d]], W_FINO * 0.7, COL.negro, null);
    linea(g, [[6.4, 1], [6.4, -d - 1]], W_FINO, COL.negro, null);
    linea(g, [[5.7, -0.7], [7.1, 0.7]], W_BASE, COL.negro, null);
    linea(g, [[5.7, -d - 0.7], [7.1, -d + 0.7]], W_BASE, COL.negro, null);
    texto(g, "\u0394", 7.6, -d / 2 - 1.1, 9, Justification.LEFT, COL.negro, "mate", null);
    ancla(g, 10.5, d + 1.2);
}

// ---------------------------------------------------------------- vinculos
function sRotulaRellena(g) {
    circulo(g, 0, 0, 1.1, COL.negro, 0, COL.negro);
}

// Rotula interna con resorte rotacional que une ambos lados
function sRotulaResorte(g) {
    linea(g, [[-9, 0], [-0.9, 0]], W_BASE, COL.negro, null);
    linea(g, [[0.9, 0], [9, 0]], W_BASE, COL.negro, null);
    lazo(g, -3.6, 0, 3.6, 0, 2.3, COL.negro);
    circulo(g, 0, 0, 0.9, COL.blanco, W_BASE, COL.negro);
    texto(g, "k\u03b8", 2.4, 3.8, 7, Justification.LEFT, COL.negro, "mate", null);
    ancla(g, 9.2, 6.8);
}

// Resorte rotacional entre dos barras que concurren en un nudo
function sResorteEntreBarras(g) {
    var a = 50 * DEG;
    linea(g, [[0, 0], [-11, 0]], W_BASE, COL.negro, null);
    linea(g, [[0, 0], [11 * Math.cos(a), 11 * Math.sin(a)]], W_BASE, COL.negro, null);
    lazo(g, -4.5, 0, 4.5 * Math.cos(a), 4.5 * Math.sin(a), 2.3, COL.negro);
    punto(g, 0, 0, 0.6);
    texto(g, "k\u03b8", 0.6, 6.4, 7, Justification.LEFT, COL.negro, "mate", null);
    ancla(g, 11.2, 8.6);
}

// Resorte (link) entre dos nudos de barras distintas
function sResorteEntreNudos(g) {
    zigzag(g, 0, 6, 0, -6, 6, 1.3, 1.5, W_BASE);
    punto(g, 0, 6, 0.6);
    punto(g, 0, -6, 0.6);
    texto(g, "k", 2.2, -0.9, 8, Justification.LEFT, COL.negro, "mate", null);
    ancla(g, 6, 6.6);
}

// Links de LALEX (colores de la HP Prime) entre dos nudos cuadrados
function nudosLink(g, col) {
    var h = 0.9;
    poligono(g, [[-9 - h, -h], [-9 + h, -h], [-9 + h, h], [-9 - h, h]], col, 0, col);
    poligono(g, [[9 - h, -h], [9 + h, -h], [9 + h, h], [9 - h, h]], col, 0, col);
}

function sLinkAxial(g) {
    zigzag(g, -9, 0, 9, 0, 8, 1.2, 3, W_BASE, COL.linkAxial);
    nudosLink(g, COL.linkAxial);
}

function sLinkTransversal(g) {
    zigzag(g, -9, 0, 9, 0, 8, 1.2, 3, W_BASE, COL.linkTrans);
    nudosLink(g, COL.linkTrans);
    flecha(g, -9, 1.5, -9, 5, COL.linkTrans, W_FINO);
    flecha(g, 9, -1.5, 9, -5, COL.linkTrans, W_FINO);
}

function sLinkRotacional(g) {
    var fin = espiral(g, 2.8, 3, 0, COL.linkRot);
    linea(g, [[-9, 0], [-0.45, 0]], W_BASE, COL.linkRot, null);
    linea(g, [[fin[0], fin[1]], [9, 0]], W_BASE, COL.linkRot, null);
    nudosLink(g, COL.linkRot);
}

// Biela / barra de armadura: articulada en ambos extremos (solo axial)
function sBiela(g) {
    linea(g, [[-9.1, 0], [9.1, 0]], W_BASE, COL.negro, null);
    circulo(g, -10, 0, 0.9, COL.blanco, W_BASE, COL.negro);
    circulo(g, 10, 0, 0.9, COL.blanco, W_BASE, COL.negro);
}

// Dos barras articuladas por separado en el mismo nudo (un pasador por barra)
function sDobleRotula(g) {
    var a = -40 * DEG;
    var r = 0.75;
    var c = Math.cos(a);
    var s = Math.sin(a);
    linea(g, [[-10, 0], [-0.9 - r, 0]], W_BASE, COL.negro, null);
    linea(g, [[0.9 + r * c, r * s], [0.9 + 10 * c, 10 * s]], W_BASE, COL.negro, null);
    circulo(g, -0.9, 0, r, COL.blanco, W_BASE, COL.negro);
    circulo(g, 0.9, 0, r, COL.blanco, W_BASE, COL.negro);
    ancla(g, 10.5, 7);
}

// Cruce de barras sin conexion: una salta sobre la otra con un semicirculo
function sCruceSinConexion(g) {
    var r = 1.7;
    linea(g, [[-10, 0], [10, 0]], W_BASE, COL.negro, null);
    conGiro(0, 0, 45, function () {
        linea(g, [[-10, 0], [-r, 0]], W_BASE, COL.negro, null);
        curva(g, nodosArco(0, 0, r, 180, 0), false, null, W_BASE, COL.negro, null);
        linea(g, [[r, 0], [10, 0]], W_BASE, COL.negro, null);
    });
}

// Nudo rigido (continuidad): esquina reforzada entre viga y columna
function sNudoRigido(g) {
    linea(g, [[11, 0], [0, 0], [0, -11]], W_BASE, COL.negro, null);
    linea(g, [[3.5, 0], [0, 0], [0, -3.5]], 2.6, COL.negro, null);
    ancla(g, 11.5, 11.5);
}

// ---------------------------------------------------------------- cargas
// Carga puntual inclinada con su angulo theta respecto de la vertical
function sCargaInclinada(g) {
    var a = 60 * DEG;
    linea(g, [[0, 0], [0, 12]], W_FINO, COL.gris55, { trazos: [1.5, 1] });
    flecha(g, 12 * Math.cos(a), 12 * Math.sin(a), 0, 0, COL.negro, W_FLECHA);
    curva(g, nodosArco(0, 0, 6.5, 60, 90), false, null, W_FINO, COL.negro, null);
    texto(g, "\u03b8", 2.2, 7.6, 8, Justification.LEFT, COL.negro, "mate", null);
    ancla(g, 7, 12.5);
}

// Distribuida en ejes locales (normal a la barra); se registra ya girada
function sDistribuidaLocal(g) {
    var q = 6;
    var xs = [-8, -4, 0, 4, 8];
    var i;
    linea(g, [[-12, 0], [12, 0]], W_BASE, COL.negro, null);
    linea(g, [[-10, 0], [-10, q], [10, q], [10, 0]], W_FLECHA, COL.negro, null);
    for (i = 0; i < xs.length; i++) {
        flecha(g, xs[i], q, xs[i], 0, COL.negro, W_FLECHA);
    }
}

// Distribuida axial (tangencial): flechas en cadena a lo largo de la barra
function sDistribuidaAxial(g) {
    var i, x;
    linea(g, [[-12, 0], [12, 0]], W_BASE, COL.negro, null);
    for (i = 0; i < 5; i++) {
        x = -11 + i * 4.6;
        flecha(g, x, 1.3, x + 3.4, 1.3, COL.negro, W_FINO);
    }
}

// Distribuida por proyeccion horizontal sobre una barra inclinada
function sDistribuidaProyectada(g) {
    var m = 5 / 12;
    var q = 12;
    var i, x;
    linea(g, [[-12, -5], [12, 5]], W_BASE, COL.negro, null);
    linea(g, [[-12, q], [12, q]], W_FLECHA, COL.negro, null);
    linea(g, [[-12, q], [-12, -5]], W_FINO, COL.gris55, { trazos: [1.5, 1] });
    linea(g, [[12, q], [12, 5]], W_FINO, COL.gris55, { trazos: [1.5, 1] });
    for (i = 0; i < 6; i++) {
        x = -10 + i * 4;
        flecha(g, x, q, x, x * m, COL.negro, W_FLECHA);
    }
}

// Carga compuesta: rampa triangular seguida de tramo uniforme
function sDistribuidaCompuesta(g) {
    var q = 7;
    var xa = -12;
    var xb = -3;
    var xs = [-9, -6, -3, 0, 3, 6, 9, 12];
    var i, h;
    linea(g, [[xa, 0], [xb, q], [12, q], [12, 0]], W_FLECHA, COL.negro, null);
    for (i = 0; i < xs.length; i++) {
        h = xs[i] < xb ? q * (xs[i] - xa) / (xb - xa) : q;
        if (h >= FLECHA_L * 1.25) {
            flecha(g, xs[i], h, xs[i], 0, COL.negro, W_FLECHA);
        }
    }
}

// Momento aplicado de arco casi completo (300 grados), sentido horario
function sMomento300(g) {
    arcoFlecha(g, 0, 0, 4.6, 240, -60, COL.negro, W_FLECHA);
    punto(g, 0, 0, 0.45);
    ancla(g, 5.8, 5.8);
}

// Reaccion momento: arco con doble trazo transversal (como la reaccion)
function sReaccionMomento(g) {
    var r = 4.6;
    var marcas = [86, 98];
    var i, a0, a1;
    arcoFlecha(g, 0, 0, r, -60, 240, COL.negro, W_FLECHA);
    for (i = 0; i < marcas.length; i++) {
        a0 = (marcas[i] - 4) * DEG;
        a1 = (marcas[i] + 4) * DEG;
        linea(g, [[(r - 1) * Math.cos(a0), (r - 1) * Math.sin(a0)], [(r + 1) * Math.cos(a1), (r + 1) * Math.sin(a1)]],
              W_FINO, COL.negro, null);
    }
    punto(g, 0, 0, 0.45);
    ancla(g, 5.8, 5.8);
}

// Variacion uniforme de temperatura: abanico de flechas desde Delta T
function sTemperaturaUniforme(g) {
    var angs = [0, 45, 90, 135, 180];
    var i, a;
    for (i = 0; i < angs.length; i++) {
        a = angs[i] * DEG;
        flecha(g, 3.4 * Math.cos(a), 3.4 * Math.sin(a), 8.5 * Math.cos(a), 8.5 * Math.sin(a), COL.calor, W_FLECHA);
    }
    texto(g, "\u0394T", 0, -1.2, 9, Justification.CENTER, COL.negro, "mate", null);
}

// Gradiente termico en el peralte: cara caliente y cara fria, peralte h
function sGradientePeralte(g) {
    poligono(g, [[-12, 2.2], [12, 2.2], [12, 3.2], [-12, 3.2]], COL.calor, 0, COL.calor);
    poligono(g, [[-12, -3.2], [12, -3.2], [12, -2.2], [-12, -2.2]], COL.frio, 0, COL.frio);
    poligono(g, [[-12, -2.2], [12, -2.2], [12, 2.2], [-12, 2.2]], COL.blanco, W_BASE, COL.negro);
    texto(g, "+\u0394T/2", 0, 4.2, 7, Justification.CENTER, COL.negro, "mate", null);
    texto(g, "\u2212\u0394T/2", 0, -6, 7, Justification.CENTER, COL.negro, "mate", null);
    conGiro(0, 0, 90, function () {
        cota(g, -2.2, 2.2, -14.5, "h", 7);
    });
}

// Error de fabricacion por flexion (deformacion previa): barra quebrada
function sErrorFlexion(g) {
    linea(g, [[-12, 0], [12, 0]], W_FINO, COL.gris55, { trazos: [1.5, 1] });
    linea(g, [[-12, 0], [0, 3.6], [12, 0]], W_BASE, COL.negro, null);
    punto(g, -12, 0, 0.55);
    punto(g, 12, 0, 0.55);
    conGiro(0, 0, 90, function () {
        cota(g, 0, 3.6, -3, "\u0394", 8);
    });
}

// Momento como vector de doble flecha (regla de la mano derecha; parrillas)
function sVectorMomento(g) {
    flechaDoble(g, -8, 0, 8, 0, COL.negro, W_FLECHA);
    texto(g, "M", 0, 1.4, 8, Justification.CENTER, COL.negro, "mate", null);
}

// Momento torsor alrededor del eje de la barra (parrilla en perspectiva)
function sTorsorBarra(g) {
    var rx = 1.4;
    var ry = 3.6;
    var k = rx / ry;
    var a0 = 120;
    var a1 = 400;
    var nod = nodosArco(0, 0, ry, a0, a1 - 16);
    var i, e, b, px, py, ux, uy, l;
    for (i = 0; i < nod.length; i++) {
        nod[i] = [nod[i][0] * k, nod[i][1], nod[i][2] * k, nod[i][3], nod[i][4] * k, nod[i][5]];
    }
    linea(g, [[-11, 0], [11, 0]], W_BASE, COL.negro, null);
    curva(g, nod, false, null, W_FLECHA, COL.negro, null);
    e = a1 * DEG;
    b = (a1 - 18) * DEG;
    px = rx * Math.cos(e);
    py = ry * Math.sin(e);
    ux = px - rx * Math.cos(b);
    uy = py - ry * Math.sin(b);
    l = Math.sqrt(ux * ux + uy * uy);
    cabeza(g, px, py, ux / l, uy / l, COL.negro, null, null);
    texto(g, "T", 2.8, 3.4, 8, Justification.LEFT, COL.negro, "mate", null);
}

// Redundante X1 como momento (estructura liberada, metodo de flexibilidad)
function sRedundanteMomento(g) {
    arcoFlecha(g, 0, 0, 4, 20, 160, COL.rojo, W_FLECHA);
    circulo(g, 0, 0, 0.8, COL.blanco, W_BASE, COL.negro);
    texto(g, "X1", 0, 5.2, 8, Justification.CENTER, COL.rojo, "mate", [1]);
    ancla(g, 5, 8);
}

// Par de redundantes X1 en un corte de barra (fuerza interna liberada)
function sRedundanteCorte(g) {
    linea(g, [[-11, 0], [-1, 0]], W_BASE, COL.negro, null);
    linea(g, [[1, 0], [11, 0]], W_BASE, COL.negro, null);
    flecha(g, -1.2, 1.6, -7, 1.6, COL.rojo, W_FLECHA);
    flecha(g, 1.2, 1.6, 7, 1.6, COL.rojo, W_FLECHA);
    texto(g, "X1", 0, 3.2, 8, Justification.CENTER, COL.rojo, "mate", [1]);
}

// ---------------------------------------------------------------- metodos
function sGdlLineal(g) {
    flecha(g, 0, 0, 9, 0, COL.gdl, W_FLECHA);
    texto(g, "1", 9.8, -1.2, 8, Justification.LEFT, COL.gdl, "rotulo", null);
    punto(g, 0, 0, 0.55);
    ancla(g, 12, 2);
}

function sGdlRotacional(g) {
    arcoFlecha(g, 0, 0, 3.4, 0, 180, COL.gdl, W_FLECHA);
    texto(g, "2", 0, 4.4, 8, Justification.CENTER, COL.gdl, "rotulo", null);
    punto(g, 0, 0, 0.55);
    ancla(g, 4.6, 7.6);
}

function sGdlVector(g) {
    flechaDoble(g, 0, 0, 9, 0, COL.gdl, W_FLECHA);
    texto(g, "3", 9.8, -1.2, 8, Justification.LEFT, COL.gdl, "rotulo", null);
    punto(g, 0, 0, 0.55);
    ancla(g, 12, 2);
}

function sNumeroBarraCuadro(g) {
    enMarco(g, "1", true, COL.rojo, 2.2, 8);
}

function sNumeroBarraCirculo(g) {
    enMarco(g, "1", false, COL.negro, 2.2, 8);
}

function sNudoCirculo(g) {
    enMarco(g, "A", false, COL.negro, 2.6, 9);
}

// Orientacion de la barra (eje local 1 de i a j)
function sOrientacionBarra(g) {
    linea(g, [[-12, 0], [12, 0]], W_BASE, COL.negro, null);
    cabeza(g, 1, 0, 1, 0, COL.negro, null, null);
    punto(g, -12, 0, 0.55);
    punto(g, 12, 0, 0.55);
    texto(g, "i", -12, -3.4, 9, Justification.CENTER, COL.negro, "mate", null);
    texto(g, "j", 12, -3.4, 9, Justification.CENTER, COL.negro, "mate", null);
}

// Deformada (elastica) sobre la barra original
function sDeformada(g) {
    linea(g, [[-12, 0], [12, 0]], W_BASE, COL.gris55, null);
    suave(g, [[-12, 0], [-6, -2.4], [0, -3.4], [6, -2.4], [12, 0]], W_BASE, COL.rojo, { trazos: [2, 1] });
    punto(g, -12, 0, 0.55);
    punto(g, 12, 0, 0.55);
}

// Convencion de signos positiva en un elemento (+N, +V, +M)
function sConvencionSignos(g) {
    poligono(g, [[-6, -2], [6, -2], [6, 2], [-6, 2]], COL.gris20, W_FINO, COL.negro);
    flecha(g, 6.4, 0, 15, 0, COL.negro, W_FLECHA);
    flecha(g, -6.4, 0, -15, 0, COL.negro, W_FLECHA);
    flecha(g, 11.2, 3.4, 11.2, -3.4, COL.negro, W_FLECHA);
    flecha(g, -11.2, -3.4, -11.2, 3.4, COL.negro, W_FLECHA);
    arcoFlecha(g, 6, 0, 3.2, -55, 55, COL.negro, W_FLECHA);
    arcoFlecha(g, -6, 0, 3.2, 235, 125, COL.negro, W_FLECHA);
    texto(g, "N", 15.4, -0.9, 7, Justification.LEFT, COL.negro, "mate", null);
    texto(g, "V", 11.9, -5.4, 7, Justification.LEFT, COL.negro, "mate", null);
    texto(g, "M", 8.4, 3.4, 7, Justification.LEFT, COL.negro, "mate", null);
}

// ---------------------------------------------------------------- anotaciones
function sEjeSaliente(g) {
    circulo(g, 0, 0, 2, COL.blanco, W_BASE, COL.negro);
    punto(g, 0, 0, 0.55);
}

function sEjeEntrante(g) {
    var d = 2 / Math.sqrt(2);
    circulo(g, 0, 0, 2, COL.blanco, W_BASE, COL.negro);
    linea(g, [[-d, -d], [d, d]], W_FINO, COL.negro, null);
    linea(g, [[-d, d], [d, -d]], W_FINO, COL.negro, null);
}

// Arco de angulo theta con el vertice en el punto de referencia
function sAngulo(g) {
    var a = 35;
    linea(g, [[0, 0], [12, 0]], W_FINO, COL.negro, null);
    linea(g, [[0, 0], [12 * Math.cos(a * DEG), 12 * Math.sin(a * DEG)]], W_FINO, COL.negro, null);
    curva(g, nodosArco(0, 0, 6, 0, a), false, null, W_FINO, COL.negro, null);
    texto(g, "\u03b8", 7.4 * Math.cos(a / 2 * DEG), 7.4 * Math.sin(a / 2 * DEG) - 1.2, 8, Justification.LEFT, COL.negro, "mate", null);
    ancla(g, 12.5, 7.5);
}

function sAnguloRecto(g) {
    linea(g, [[10, 0], [0, 0], [0, 10]], W_FINO, COL.negro, null);
    linea(g, [[2.2, 0], [2.2, 2.2], [0, 2.2]], W_FINO, COL.negro, null);
    ancla(g, 10.5, 10.5);
}

function sParalelismo(g) {
    linea(g, [[-8, 0], [8, 0]], W_BASE, COL.negro, null);
    linea(g, [[-1.4, -1.6], [0.2, 1.6]], W_FINO, COL.negro, null);
    linea(g, [[-0.2, -1.6], [1.4, 1.6]], W_FINO, COL.negro, null);
}

// Corte ondulado sobre la barra (apertura de anillos, grado de hiperestaticidad)
function sCorteOndulado(g) {
    linea(g, [[-10, 0], [10, 0]], W_BASE, COL.negro, null);
    suave(g, [[-0.8, -3.2], [0.8, -1.6], [-0.8, 0], [0.8, 1.6], [-0.8, 3.2]], W_BASE, COL.negro, null);
}

// Origen de la coordenada x de un tramo (integracion por tramos)
function sOrigenCoordenada(g) {
    linea(g, [[-10, 0], [10, 0]], W_BASE, COL.negro, null);
    linea(g, [[-8, -1.5], [-8, 3]], W_FINO, COL.negro, null);
    flecha(g, -8, 2.2, -2, 2.2, COL.negro, W_FINO);
    texto(g, "x", -1.2, 1.6, 8, Justification.LEFT, COL.negro, "mate", null);
}

function sCotaFlechas(g) {
    linea(g, [[-15, 1.5], [-15, -1]], W_FINO * 0.7, COL.negro, null);
    linea(g, [[15, 1.5], [15, -1]], W_FINO * 0.7, COL.negro, null);
    linea(g, [[-15 + FLECHA_L * 0.85, 0], [15 - FLECHA_L * 0.85, 0]], W_FINO, COL.negro, null);
    cabeza(g, -15, 0, -1, 0, COL.negro, null, null);
    cabeza(g, 15, 0, 1, 0, COL.negro, null, null);
    texto(g, "L", 0, 1.2, 8, Justification.CENTER, COL.negro, "rotulo", null);
}

// Valor en caja (resultados de LALEX: maximos, ordenadas, ubicaciones)
function sValorCaja(g) {
    poligono(g, [[-8, -2.6], [8, -2.6], [8, 2.6], [-8, 2.6]], COL.blanco, W_FINO, COL.gris55);
    texto(g, "12.50", 0, -0.9, 7, Justification.CENTER, COL.negro, "rotulo", null);
}

function sCentroide(g) {
    linea(g, [[0, -7], [0, 7]], W_FINO, COL.gris55, { trazos: [1.5, 1] });
    linea(g, [[-1.6, -1.6], [1.6, 1.6]], W_BASE, COL.negro, null);
    linea(g, [[-1.6, 1.6], [1.6, -1.6]], W_BASE, COL.negro, null);
}

// ---------------------------------------------------------------- edificios
function sColumnaRectangular(g) {
    poligono(g, [[-2.5, -2.5], [2.5, -2.5], [2.5, 2.5], [-2.5, 2.5]], COL.negro, 0, COL.negro);
}

function sColumnaCircular(g) {
    circulo(g, 0, 0, 2.5, COL.negro, 0, COL.negro);
}

function sPlacaL(g) {
    poligono(g, [[-8, -5], [8, -5], [8, -3.4], [-6.4, -3.4], [-6.4, 7], [-8, 7]], COL.negro, 0, COL.negro);
}

// Identificador de portico en planta (P1) con su sentido positivo
function sIdentificadorPortico(g) {
    linea(g, [[-14, 0], [14, 0]], W_FINO, COL.gris55, { trazos: [5, 1.2, 0.8, 1.2] });
    flecha(g, -7.2, 0, 4, 0, COL.rojo, W_FLECHA);
    circulo(g, -10, 0, 2.6, COL.blanco, 0.75, COL.rojo);
    texto(g, "P1", -10, -0.9, 7, Justification.CENTER, COL.rojo, "rotulo", null);
}

// Grados de libertad de un diafragma rigido (ux, uy, giro) en el CM
function sGdlDiafragma(g) {
    poligono(g, [[-11, -6.5], [11, -6.5], [11, 6.5], [-11, 6.5]], COL.gris20, W_FINO, COL.negro);
    flecha(g, 0, 0, 8, 0, COL.gdl, W_FLECHA);
    flecha(g, 0, 0, 0, 5.6, COL.gdl, W_FLECHA);
    arcoFlecha(g, 0, 0, 3, 110, 340, COL.gdl, W_FLECHA);
    texto(g, "1", 8.6, -1.1, 7, Justification.LEFT, COL.gdl, "rotulo", null);
    texto(g, "2", 0.8, 4.4, 7, Justification.LEFT, COL.gdl, "rotulo", null);
    texto(g, "3", -4.4, 1.6, 7, Justification.CENTER, COL.gdl, "rotulo", null);
    punto(g, 0, 0, 0.55);
}

// Seccion rectangular b x h con ejes locales en el centroide
function sSeccionRectangular(g) {
    poligono(g, [[-4, -6], [4, -6], [4, 6], [-4, 6]], COL.blanco, W_BASE, COL.negro);
    flecha(g, 0, 0, 3.2, 0, COL.gdl, W_FINO);
    flecha(g, 0, 0, 0, 4.2, COL.gdl, W_FINO);
    punto(g, 0, 0, 0.4);
    cota(g, -4, 4, -8.5, "b", 7);
    conGiro(0, 0, 90, function () {
        cota(g, -6, 6, -6.8, "h", 7);
    });
}

// ---------------------------------------------------------------- catalogo
// [seccion, nombre del simbolo, etiqueta del muestrario, funcion, columnas]
var CATALOGO = [
    ["Apoyos (LALEX tipos 1\u20136)", "Apoyo empotrado horizontal", "Empotrado (base)", sEmpotradoH, 1],
    ["", "Apoyo empotrado vertical", "Empotrado (muro)", sEmpotradoV, 1],
    ["", "Apoyo fijo articulado", "Apoyo fijo", sApoyoFijo, 1],
    ["", "Apoyo movil rodillo", "Apoyo m\u00f3vil (rodillo)", sApoyoMovil, 1],
    ["", "Apoyo elastico lineal", "Apoyo el\u00e1stico lineal", sApoyoElasticoLineal, 1],
    ["", "Apoyo elastico rotacional", "Apoyo el\u00e1stico rotacional", sApoyoElasticoRotacional, 1],
    ["", "Apoyo guiado patin horizontal", "Empotr. m\u00f3vil / pat\u00edn", sPatin, 1],
    ["", "Apoyo guiado patin vertical", "Pat\u00edn vertical", sPatin, 1, -90],
    ["", "Asentamiento impuesto", "Asentamiento \u03b4", sAsentamiento, 1],
    ["Nudos, liberaciones y resortes", "Nudo", "Nudo", sNudo, 1],
    ["", "Rotula interna M0", "R\u00f3tula (M = 0)", sRotula, 1],
    ["", "Liberacion cortante V0", "Deslizadera (V = 0)", sDeslizadera, 1],
    ["", "Liberacion axial N0", "Manguito (N = 0)", sManguito, 1],
    ["", "Resorte lineal", "Resorte lineal", sResorteLineal, 1],
    ["", "Resorte rotacional", "Resorte rotacional", sResorteRotacional, 1],
    ["", "Brazo rigido", "Brazo r\u00edgido (EI = \u221e)", sBrazoRigido, 1],
    ["Cargas y acciones", "Carga puntual", "Carga puntual", sCargaPuntual, 1],
    ["", "Reaccion", "Reacci\u00f3n", sReaccion, 1],
    ["", "Momento horario", "Momento horario", sMomentoHorario, 1],
    ["", "Momento antihorario", "Momento antihorario", sMomentoAntihorario, 1],
    ["", "Carga distribuida uniforme modulo", "Distribuida (m\u00f3dulo)", sDistribuidaUniforme, 1],
    ["", "Carga distribuida triangular", "Triangular", sDistribuidaTriangular, 1],
    ["", "Carga distribuida trapezoidal", "Trapezoidal", sDistribuidaTrapezoidal, 1],
    ["", "Temperatura", "Temperatura Ts / Ti", sTemperatura, 1],
    ["", "Error de fabrica", "Error de f\u00e1brica \u0394L", sErrorFabrica, 1],
    ["", "Tandem HL-93", "T\u00e1ndem HL-93", sTandemHL93, 1],
    ["", "Camion HL-93", "Cami\u00f3n HL-93", sCamionHL93, 2],
    ["Resultados, ejes y referencias", "Signo positivo", "Diagrama (+)", sSignoPositivo, 1],
    ["", "Signo negativo", "Diagrama (\u2212)", sSignoNegativo, 1],
    ["", "Ejes locales 1-2-3", "Ejes locales 1-2-3", sEjesLocales, 1],
    ["", "Sistema global X-Y", "Global X\u2013Y", sSistemaXY, 1],
    ["", "Sistema global X-Y-Z", "Global X\u2013Y\u2013Z", sSistemaXYZ, 1],
    ["", "Centro de masa CM", "Centro de masa", sCentroMasa, 1],
    ["", "Centro de rigidez CR", "Centro de rigidez", sCentroRigidez, 1],
    ["", "Burbuja de eje", "Burbuja de eje", sBurbujaEje, 1],
    ["", "Linea de corte A-A", "Corte A\u2013A", sLineaCorte, 1],
    ["", "Quiebre de barra", "Quiebre", sQuiebre, 1],
    ["", "Cota", "Cota", sCota, 1],
    ["", "Nivel", "Nivel", sNivel, 1],
    ["Apoyos en otras orientaciones y compuestos", "Apoyo fijo inclinado", "Apoyo fijo inclinado \u03b8", sApoyoFijoInclinado, 1],
    ["", "Apoyo movil inclinado", "Apoyo m\u00f3vil inclinado \u03b8", sApoyoMovilInclinado, 1],
    ["", "Apoyo fijo colgado", "Apoyo fijo (techo)", sApoyoFijo, 1, 180],
    ["", "Apoyo fijo en muro", "Apoyo fijo (muro)", sApoyoFijo, 1, -90],
    ["", "Apoyo movil en muro", "Apoyo m\u00f3vil (muro)", sApoyoMovil, 1, -90],
    ["", "Rodillo simple", "Rodillo simple", sRodilloSimple, 1],
    ["", "Apoyo sobre rodillos", "Placa sobre rodillos", sApoyoRodillos, 1],
    ["", "Patin contra muro", "Pat\u00edn contra muro", sPatinMuro, 1],
    ["", "Patin contra muro con resorte", "Pat\u00edn + resorte", sPatinMuroResorte, 1],
    ["", "Apoyo movil con resorte horizontal", "M\u00f3vil + resorte kx", sMovilResorte, 1],
    ["", "Resortes biaxiales kx ky", "Resortes kx \u00b7 ky", sResortesBiaxiales, 1],
    ["", "Resorte colgado", "Resorte colgado", sApoyoElasticoLineal, 1, 180],
    ["", "Resorte inclinado", "Resorte inclinado", sApoyoElasticoLineal, 1, -35],
    ["", "Apoyo fijo con resorte rotacional", "Fijo + resorte k\u03b8", sFijoResorteRotacional, 1],
    ["", "Giro impuesto", "Giro impuesto \u03c6", sGiroImpuesto, 1],
    ["", "Asentamiento acotado", "Asentamiento \u0394 (cota)", sAsentamientoCota, 1],
    ["V\u00ednculos, barras y resortes entre elementos", "Rotula rellena", "R\u00f3tula (punto lleno)", sRotulaRellena, 1],
    ["", "Rotula con resorte rotacional", "R\u00f3tula + resorte k\u03b8", sRotulaResorte, 1],
    ["", "Resorte rotacional entre barras", "Resorte entre barras", sResorteEntreBarras, 1],
    ["", "Resorte entre nudos", "Resorte entre nudos", sResorteEntreNudos, 1],
    ["", "Link axial", "Link axial", sLinkAxial, 1],
    ["", "Link transversal", "Link transversal", sLinkTransversal, 1],
    ["", "Link rotacional", "Link rotacional", sLinkRotacional, 1],
    ["", "Biela articulada", "Biela / barra de armadura", sBiela, 1],
    ["", "Doble rotula en nudo", "Doble r\u00f3tula en nudo", sDobleRotula, 1],
    ["", "Cruce sin conexion", "Cruce sin conexi\u00f3n", sCruceSinConexion, 1],
    ["", "Nudo rigido", "Nudo r\u00edgido", sNudoRigido, 1],
    ["Cargas y acciones impuestas", "Carga puntual inclinada", "Carga inclinada \u03b8", sCargaInclinada, 1],
    ["", "Distribuida normal a barra inclinada", "Distribuida local (normal)", sDistribuidaLocal, 1, 30],
    ["", "Distribuida axial", "Distribuida axial", sDistribuidaAxial, 1],
    ["", "Distribuida en proyeccion horizontal", "Distribuida proyectada", sDistribuidaProyectada, 1],
    ["", "Distribuida compuesta", "Triangular + uniforme", sDistribuidaCompuesta, 1],
    ["", "Distribuida lateral", "Distribuida lateral", sDistribuidaUniforme, 1, 90],
    ["", "Momento de arco amplio", "Momento (arco 300\u00b0)", sMomento300, 1],
    ["", "Reaccion momento", "Reacci\u00f3n momento", sReaccionMomento, 1],
    ["", "Temperatura uniforme", "Temperatura uniforme \u0394T", sTemperaturaUniforme, 1],
    ["", "Gradiente termico en el peralte", "Gradiente t\u00e9rmico", sGradientePeralte, 1],
    ["", "Error de fabricacion por flexion", "Error de fabricaci\u00f3n \u0394", sErrorFlexion, 1],
    ["", "Vector momento", "Vector momento", sVectorMomento, 1],
    ["", "Momento torsor", "Momento torsor", sTorsorBarra, 1],
    ["", "Redundante momento", "Redundante X1 (giro)", sRedundanteMomento, 1],
    ["", "Redundante en corte", "Redundante X1 (corte)", sRedundanteCorte, 1],
    ["M\u00e9todos: grados de libertad, numeraci\u00f3n y convenciones", "GDL lineal", "GDL lineal", sGdlLineal, 1],
    ["", "GDL rotacional", "GDL rotacional", sGdlRotacional, 1],
    ["", "GDL vector de giro", "GDL giro (parrilla)", sGdlVector, 1],
    ["", "Numero de barra cuadro", "N\u00ba de barra (cuadro)", sNumeroBarraCuadro, 1],
    ["", "Numero de barra circulo", "N\u00ba de barra (c\u00edrculo)", sNumeroBarraCirculo, 1],
    ["", "Nudo rotulado", "Nudo rotulado", sNudoCirculo, 1],
    ["", "Orientacion de barra i-j", "Orientaci\u00f3n i \u2192 j", sOrientacionBarra, 1],
    ["", "Deformada", "Deformada (el\u00e1stica)", sDeformada, 1],
    ["", "Convencion de signos", "Convenci\u00f3n (+N, +V, +M)", sConvencionSignos, 1],
    ["Geometr\u00eda y anotaciones", "Eje saliente", "Eje saliente \u2299", sEjeSaliente, 1],
    ["", "Eje entrante", "Eje entrante \u2297", sEjeEntrante, 1],
    ["", "Angulo", "\u00c1ngulo \u03b8", sAngulo, 1],
    ["", "Angulo recto", "\u00c1ngulo recto", sAnguloRecto, 1],
    ["", "Paralelismo", "Paralelas //", sParalelismo, 1],
    ["", "Corte ondulado", "Corte (anillo abierto)", sCorteOndulado, 1],
    ["", "Origen de coordenada", "Origen de x (tramo)", sOrigenCoordenada, 1],
    ["", "Cota con flechas", "Cota con flechas", sCotaFlechas, 1],
    ["", "Valor en caja", "Valor en caja", sValorCaja, 1],
    ["", "Centroide", "Centroide", sCentroide, 1],
    ["Edificios en planta y secciones", "Columna rectangular en planta", "Columna (planta)", sColumnaRectangular, 1],
    ["", "Columna circular en planta", "Columna circular", sColumnaCircular, 1],
    ["", "Placa en L en planta", "Placa en L (planta)", sPlacaL, 1],
    ["", "Identificador de portico", "P\u00f3rtico P1", sIdentificadorPortico, 1],
    ["", "GDL de diafragma rigido", "GDL de diafragma", sGdlDiafragma, 1],
    ["", "Seccion rectangular", "Secci\u00f3n b \u00d7 h", sSeccionRectangular, 1]
];

// ---------------------------------------------------------------- muestrario
function distribuir() {
    // Calcula la celda (fila, columna) de cada entrada; nueva fila por seccion
    var pos = [];
    var fila = -1;
    var col = COLUMNAS;
    var secciones = 0;
    var i, ancho;
    for (i = 0; i < CATALOGO.length; i++) {
        ancho = CATALOGO[i][4];
        if (CATALOGO[i][0] !== "") {
            fila++;
            col = 0;
            secciones++;
        } else if (col + ancho > COLUMNAS) {
            fila++;
            col = 0;
        }
        pos.push({ fila: fila, col: col, secciones: secciones });
        col += ancho;
    }
    return { pos: pos, filas: fila + 1, secciones: secciones };
}

function rutaBiblioteca() {
    // %APPDATA%\Adobe\Adobe Illustrator <ver> Settings\<idioma>\x64\Simbolos
    var mayor = String(app.version).split(".")[0];
    var base = Folder.userData.fsName + "\\Adobe\\Adobe Illustrator " + mayor + " Settings\\" + app.locale + "\\x64";
    var es = new Folder(base + "\\S\u00edmbolos");
    var en = new Folder(base + "\\Symbols");
    if (en.exists && !es.exists) {
        return en;
    }
    return es;
}

function main() {
    var dist = distribuir();
    var anchoMM = 2 * MARGEN + COLUMNAS * CELDA_W;
    var altoMM = 2 * MARGEN + TITULO_H + dist.secciones * SECCION_H + dist.filas * CELDA_H;

    var doc = app.documents.add(DocumentColorSpace.CMYK, anchoMM * MM, altoMM * MM);
    var sistemaPrevio = app.coordinateSystem;
    app.coordinateSystem = CoordinateSystem.DOCUMENTCOORDINATESYSTEM;
    doc.rulerUnits = RulerUnits.Millimeters;

    COL.negro = cmyk(0, 0, 0, 100);
    COL.blanco = cmyk(0, 0, 0, 0);
    COL.gris20 = cmyk(0, 0, 0, 20);
    COL.gris55 = cmyk(0, 0, 0, 55);
    COL.diagPos = cmyk(20, 0, 0, 0);
    COL.diagNeg = cmyk(0, 20, 0, 0);
    COL.eje1 = cmyk(0, 100, 100, 0);
    COL.eje2 = cmyk(75, 0, 100, 0);
    COL.eje3 = cmyk(100, 55, 0, 0);
    COL.calor = cmyk(0, 65, 90, 0);
    COL.frio = cmyk(70, 15, 0, 0);
    COL.gdl = cmyk(100, 55, 0, 0);          // grados de libertad / coordenadas
    COL.rojo = cmyk(0, 100, 100, 0);        // redundantes, numeros de barra
    COL.linkAxial = cmyk(0, 50, 100, 22);   // LALEX link axial RGB(200,100,0)
    COL.linkTrans = cmyk(85, 0, 62, 49);    // LALEX link transversal RGB(20,130,50)
    COL.linkRot = cmyk(22, 78, 0, 29);      // LALEX link rotacional RGB(140,40,180)

    FUENTES.rotulo = fuente(["MyriadPro-Regular", "ArialMT", "Helvetica"]);
    FUENTES.titulo = fuente(["MyriadPro-Bold", "Arial-BoldMT", "Helvetica-Bold"]);
    FUENTES.mate = fuente(["MinionPro-It", "TimesNewRomanPS-ItalicMT", "Times-Italic"]);

    var ab = doc.artboards[0].artboardRect;   // [izq, sup, der, inf] en pt
    var x0 = ab[0] / MM + MARGEN;
    var yTop = ab[1] / MM - MARGEN;

    var capa = doc.layers[0];
    capa.name = "Muestrario LALEX";

    // Titulo
    fijarT(x0, yTop, 0);
    texto(capa, "LALEX \u00b7 S\u00edmbolos estructurales", 0, -7, 15, Justification.LEFT, COL.negro, "titulo", null);
    texto(capa, "Trazo base 1 pt \u00b7 achurado 0.5 pt a 45\u00b0 \u00b7 negro K100 \u00b7 referencia del s\u00edmbolo en el nudo \u00b7 panel Ventana > S\u00edmbolos",
          0, -13, 7.5, Justification.LEFT, COL.gris55, "rotulo", null);

    var i, e, p, yFila, cx, cy, g, sym, inst, pos, etiquetaY;
    var errores = [];
    var creados = 0;
    var ySeccion = yTop - TITULO_H;

    for (i = 0; i < CATALOGO.length; i++) {
        e = CATALOGO[i];
        p = dist.pos[i];
        yFila = yTop - TITULO_H - p.secciones * SECCION_H - p.fila * CELDA_H;

        if (e[0] !== "") {
            ySeccion = yFila + SECCION_H;
            fijarT(x0, ySeccion, 0);
            texto(capa, e[0], 0, -5.5, 9.5, Justification.LEFT, COL.negro, "titulo", null);
            linea(capa, [[0, -7.2], [COLUMNAS * CELDA_W, -7.2]], 0.35, COL.gris55, null);
        }
        // Centro de dibujo de la celda (la etiqueta va debajo)
        cx = x0 + (p.col + e[4] / 2) * CELDA_W;
        cy = yFila - CELDA_H * 0.45;
        etiquetaY = yFila - CELDA_H + 3;

        try {
            g = capa.groupItems.add();
            fijarT(cx, cy, e.length > 5 ? e[5] : 0);
            e[3](g);
            g.name = "LALEX \u00b7 " + e[1];
            pos = g.position;
            try {
                sym = doc.symbols.add(g, SymbolRegistrationPoint.SYMBOLCENTERPOINT);
            } catch (eReg) {
                sym = doc.symbols.add(g);
            }
            sym.name = "LALEX \u00b7 " + e[1];
            inst = capa.symbolItems.add(sym);
            inst.position = pos;
            inst.name = sym.name;
            creados++;
            try {
                g.remove();
            } catch (eRem) {
                // Si Illustrator ya sustituyo el arte por la instancia
            }
        } catch (err) {
            errores.push(e[1] + ": " + err.message);
        }

        fijarT(cx, etiquetaY, 0);
        texto(capa, e[2], 0, 0, 7, Justification.CENTER, COL.gris55, "rotulo", null);
    }

    app.coordinateSystem = sistemaPrevio;

    // Cuadro final: como guardar la biblioteca reutilizable
    var carpeta = rutaBiblioteca();
    var nombreLib = "simbolos_estructurales_lalex.ai";
    var mensaje = "Se registraron " + creados + " s\u00edmbolos en el panel S\u00edmbolos (Ventana > S\u00edmbolos).\n\n" +
        "Para usarlos en cualquier documento como biblioteca:\n" +
        "1. Archivo > Guardar como > Adobe Illustrator (.ai)\n" +
        "2. Nombre: " + nombreLib + "\n" +
        "3. Carpeta: " + carpeta.fsName + "\n" +
        "4. Reinicia Illustrator: aparecer\u00e1 en Panel S\u00edmbolos > Bibliotecas de s\u00edmbolos > Definido por el usuario.\n\n" +
        "Para cada uso: arrastra el s\u00edmbolo al nudo; su centro coincide con el nudo.\n" +
        "Para editar un ejemplar: bot\u00f3n Romper v\u00ednculo del panel S\u00edmbolos.";
    if (errores.length > 0) {
        mensaje += "\n\nNo se pudieron crear:\n" + errores.join("\n");
    }
    alert(mensaje);

    if (confirm("\u00bfGuardar ahora la biblioteca en\n" + carpeta.fsName + "\\" + nombreLib + "?")) {
        var destino = new File(carpeta.fsName + "\\" + nombreLib);
        if (destino.exists && !confirm("Ya existe " + nombreLib + ". \u00bfReemplazarla?")) {
            return;
        }
        if (!carpeta.exists) {
            carpeta.create();
        }
        try {
            doc.saveAs(destino, new IllustratorSaveOptions());
            alert("Biblioteca guardada. Reinicia Illustrator para verla en Bibliotecas de s\u00edmbolos > Definido por el usuario.");
        } catch (eSave) {
            alert("No se pudo guardar la biblioteca:\n" + eSave.message);
        }
    }
}

main();

})();
