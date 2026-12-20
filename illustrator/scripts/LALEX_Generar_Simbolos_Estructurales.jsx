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

function sApoyoFijo(g) {
    tierra(g, 4.6, -TRI_H);
    triangulo(g, true);
    ancla(g, 5, TRI_H + ACHURADO_PROF + 0.3);
}

function sApoyoMovil(g) {
    var r = 0.75;
    var yT = -TRI_H - 2 * r;
    tierra(g, 4.6, yT);
    circulo(g, -1.5, -TRI_H - r, r, COL.blanco, 0.75, COL.negro);
    circulo(g, 1.5, -TRI_H - r, r, COL.blanco, 0.75, COL.negro);
    triangulo(g, true);
    ancla(g, 5, -yT + ACHURADO_PROF + 0.3);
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
function zigzag(g, x1, y1, x2, y2, n, amp, recto, w) {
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
    linea(g, pts, w || W_BASE, COL.negro, null);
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

function espiral(g, rExt, vueltas, aInicio) {
    var nodos = nodosEspiral(0.45, rExt, vueltas, aInicio);
    curva(g, nodos, false, null, W_BASE, COL.negro, null);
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
    ["", "Nivel", "Nivel", sNivel, 1]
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
