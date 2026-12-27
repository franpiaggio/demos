"""Mide el paso del ojo entre las copas y los flejes de Di-Octo.

Ejecutar con python3 cruce.py. Lee la malla y la trayectoria de index.html.
Requiere Node.js y NumPy. Para ensayar otras trayectorias se puede pasar un
JSON con una lista de fotogramas como argumento o utilizar - para leer stdin.
cam[:3] contiene la posición del ojo y lens[3] la fase angular en radianes.
El recorrido de 15 a 22 segundos incluye el cruce en 18,6 s a 120 muestras por segundo.
"""
import argparse
import json
from pathlib import Path
import re
import sys
import subprocess

import numpy as np


RAIZ = Path(__file__).resolve().parent
TAU = 2 * np.pi
INICIO, FIN, FPS = 15, 22, 120


def producto(a, b):
    return np.einsum('...i,...i->...', a, b)


def superficies():
    """Reconstruye una sola rama en coordenadas del pivote, sin rotación."""
    html = (RAIZ / 'index.html').read_text(encoding='utf-8')
    texto = html.split('// Superficies paramétricas.')[1].split('void pedestal')[0]
    glsl = re.sub(r'\s+', '', texto)
    mallas = {i: (x, y, n) for i, x, y, n in json.loads(html.split('const meshes=')[1].split(';')[0])}

    def leer(molde):
        codigo = re.escape(molde).replace('@', r'(\d*\.?\d+|\d+\.)')
        grupo = re.search(codigo, glsl)
        if grupo is None:
            raise ValueError(f'Cambió el shader en {molde}')
        return tuple(map(float, grupo.groups()))

    def tabla(nombre):
        grupo = re.search(nombre + r'\[16\]=float\[16\]\(([^)]+)\)', glsl)
        if grupo is None:
            raise ValueError(f'Falta la tabla {nombre}')
        return np.fromstring(grupo[1], sep=',')

    arco, curva = leer('ARC=@,CURVE=@')
    w0, w2, w1 = leer('widthAt(floats){return@+@*sq(1.-s)+@*(1.-s)')
    e0, e1 = leer('vec2h=vec2(widthAt(s),@-@*s)')
    potencia, = leer('offset=sign(u)*pow(abs(u),vec2(@))*h')
    giro, = leer('floattilt=@*(1.-s)')
    union, = leer('widthAt(root)-@')
    esfera, = leer('floath=sqrt(@-q*q)')
    altura, = leer('q*edge+(@-h)*axis')
    rebaje, relieve = leer('P-=lip*radius*(@*edge-@*axis)')
    sitios, radios = tabla('sites'), tabla('radii')
    nx, ny, n = mallas[0]
    ex, ey, ramas = mallas[1]
    if n != ramas * len(radios) or len(sitios) != len(radios) or ramas != 36:
        raise ValueError('La cantidad de instancias cambió')

    def ancho(s):
        return w0 + w2 * (1 - s)**2 + w1 * (1 - s)

    def exterior(a):
        return np.stack((np.sin(a), np.zeros_like(a), -np.cos(a)), axis=-1)

    def nervio(s):
        return curva * (exterior(arco * s) - exterior(0.))

    tangente = np.array([0., 1., 0.])
    u = np.linspace(0, TAU, nx + 1)[None, :, None]
    v = np.linspace(0, 1, ny + 1)[:, None, None]
    q = np.minimum(1., v * ny / (ny - 1))
    labio = v >= .999
    casquete = altura - np.sqrt(esfera - q*q) + relieve * labio
    copas = []
    for s, r in zip(sitios, radios):
        inc = giro * (1 - s)
        raiz = s - r * np.sin(inc) / (arco * curva)
        soldadura = nervio(raiz) + exterior(arco * raiz) * (ancho(raiz) - union)
        a = arco * s + inc
        eje = np.array([np.cos(a), 0., np.sin(a)])
        centro = soldadura + r * exterior(a)
        borde = np.cos(u) * exterior(a) + np.sin(u) * tangente
        copas.append(centro + r * ((q - labio * rebaje) * borde + casquete * eje))

    u = np.linspace(0, TAU, ex + 1)[None, :, None]
    s = np.linspace(0, 1, ey + 1)[:, None]

    def perfil(valor):
        return np.sign(valor) * np.abs(valor)**potencia

    fleje = (nervio(s) + exterior(arco * s) * ancho(s)[..., None] * perfil(np.cos(u))
             + tangente * (e0 - e1 * s)[..., None] * perfil(np.sin(u)))
    return Malla(np.array(copas)), Malla(fleje[None])


class Malla:
    """Usa la misma diagonal que el TRIANGLE_STRIP de egl.py."""

    def __init__(self, puntos):
        a, b = puntos[:, :-1, :-1], puntos[:, 1:, :-1]
        c, d = puntos[:, :-1, 1:], puntos[:, 1:, 1:]
        caras = np.stack((a, b, c, c, b, d), axis=-2).reshape(len(puntos), -1, 3, 3)
        ids = np.repeat(np.arange(len(puntos)), caras.shape[1])
        caras = caras.reshape(-1, 3, 3)
        normales = np.cross(caras[:, 1] - caras[:, 0], caras[:, 2] - caras[:, 0])
        valido = producto(normales, normales) > 1e-28
        self.ids, self.caras = ids[valido], caras[valido]
        self.centros = self.caras.mean(axis=1)
        delta = self.caras - self.centros[:, None]
        self.radios = np.sqrt(producto(delta, delta).max(axis=1))
        self.cuadrados = producto(self.centros, self.centros)
        self.alcance = np.linalg.norm(puntos[..., [0, 2]], axis=-1).max()

    def minimo(self, ojos):
        # El centro de cada triángulo pertenece a su cara. Su distancia sirve
        # de cota superior para descartar esferas que no pueden mejorarla.
        d2 = (producto(ojos, ojos)[:, None] + self.cuadrados[None]
              - 2 * np.einsum('ji,ki->jk', ojos, self.centros))
        limite = np.sqrt(max(0., d2.min())) + 1e-10
        ramas, caras = np.nonzero(d2 <= (limite + self.radios)**2 + 1e-13)
        p = ojos[ramas]
        a, b, c = self.caras[caras].transpose(1, 0, 2)
        normal = np.cross(b-a, c-a)
        altura = producto(p-a, normal) / producto(normal, normal)
        pie = p - normal * altura[:, None]
        dentro = np.ones(len(p), dtype=bool)
        candidatos = []
        for origen, fin in ((a, b), (b, c), (c, a)):
            d = fin - origen
            dentro &= producto(np.cross(d, pie-origen), normal) >= 0
            t = np.clip(producto(p-origen, d) / producto(d, d), 0, 1)
            candidatos.append(origen + t[:, None] * d)
        candidatos = np.stack([pie] + candidatos)
        dif = candidatos - p
        distancias = producto(dif, dif)
        distancias[0, ~dentro] = np.inf
        k, j = np.unravel_index(distancias.argmin(), distancias.shape)
        return np.sqrt(distancias[k, j]), ramas[j], self.ids[caras[j]], candidatos[k, j]


def hacer_medicion(t, cam, fase, mallas):
    # En lugar de animar 576 copas, transformamos la cámara al sistema
    # local de cada rama. La segunda mitad de cada pivote gira media vuelta.
    alfa = np.repeat(np.arange(18) * TAU / 18, 2)
    fase_local = fase + (np.arange(36) % 2) * np.pi
    ca, sa = np.cos(alfa), np.sin(alfa)
    cp, sp = np.cos(fase_local), np.sin(fase_local)
    x, y, z = cam
    dr, dt = x * ca + y * sa - 1, y * ca - x * sa
    ojos = np.stack((dr * cp + z * sp, dt, z * cp - dr * sp), axis=-1)
    for malla in mallas:
        distancia, rama, pieza, (u, v, w) = malla.minimo(ojos)
        r = 1 + u * cp[rama] - w * sp[rama]
        punto = np.array([r * ca[rama] - v * sa[rama], r * sa[rama] + v * ca[rama],
                          u * sp[rama] + w * cp[rama]])
        yield distancia, t, rama, pieza, punto, cam, fase


def recorrido():
    html = (RAIZ / 'index.html').read_text(encoding='utf-8')
    inicio = html.index('const TAU=2*Math.PI')
    fin = html.index('const $=', inicio)
    cantidad = (FIN - INICIO) * FPS + 1
    programa = html[inicio:fin] + f"""
const frames = Array.from({{length:{cantidad}}}, (_,i)=>frameAt({INICIO}+i/{FPS}, 9/16));
console.log(JSON.stringify(frames));
"""
    salida = subprocess.run(['node'], input=programa, text=True, capture_output=True)
    if salida.returncode:
        raise ValueError(salida.stderr)
    return json.loads(salida.stdout)


def ejecutar():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('archivo', nargs='?', default=None, help='Archivo JSON o - para la entrada estándar')
    cli.add_argument('--margen', type=float, default=0., help='Separación requerida en radios del aro')
    cli.add_argument('--pasos', type=int, default=1, help='Subdivisiones lineales por intervalo de tiempo')
    args = cli.parse_args()
    if args.pasos < 1 or not np.isfinite(args.margen) or args.margen < 0:
        cli.error('Revisá los pasos y el margen solicitado')
    if args.archivo is None:
        frames = recorrido()
    else:
        frames = json.load(sys.stdin) if args.archivo == '-' else json.loads(Path(args.archivo).read_text())
    datos = np.array([[f['time'], *f['cam'][:3], f['lens'][3]] for f in frames], dtype=float)
    if datos.ndim != 2 or datos.shape[1] != 5 or not np.isfinite(datos).all():
        raise ValueError('Se requieren fotogramas con time, cam[:3] y lens[3] finitos')
    datos = datos[np.argsort(datos[:, 0])]
    if args.pasos > 1:
        datos[:, 4] = np.unwrap(datos[:, 4])
        q = np.arange(args.pasos)[None, :, None] / args.pasos
        extra = datos[:-1, None] * (1-q) + datos[1:, None] * q
        datos = np.vstack((extra.reshape(-1, 5), datos[-1]))
    datos = datos[(datos[:, 0] >= INICIO - 1e-9) & (datos[:, 0] <= FIN + 1e-9)]
    if not len(datos):
        raise ValueError(f'No hay muestras entre {INICIO} y {FIN} segundos')

    mallas = superficies()
    series = list(zip(*(hacer_medicion(f[0], f[1:4], f[4], mallas) for f in datos)))
    print(f'{len(datos)} muestras entre {datos[0, 0]:.6f} s y {datos[-1, 0]:.6f} s')
    minimo = np.inf
    for nombre, serie, malla in zip(('Copas', 'Flejes'), series, mallas):
        d, t, rama, pieza, p, cam, fase = min(serie, key=lambda v: v[0])
        minimo = min(minimo, d)
        etiqueta = f', copa {pieza + 1}' if nombre == 'Copas' else ''
        print(f'{nombre}   {d:.8f} R en {t:.6f} s, pivote {rama // 2 + 1}, rama {1 + rama % 2}{etiqueta}')
        print(f'  Ojo {cam.round(7)}    Superficie {p.round(7)}    Fase {fase:.7f} rad')
        if len(datos) > 1:
            # La distancia es 1-Lipschitz respecto al movimiento relativo.
            # Para interpolación lineal basta ir al extremo más cercano.
            ds = np.array([v[0] for v in serie])
            movimiento = np.linalg.norm(np.diff(datos[:, 1:4], axis=0), axis=1)
            movimiento += malla.alcance * np.abs(np.diff(np.unwrap(datos[:, 4])))
            cota = np.minimum(ds[:-1], ds[1:]) - .5 * movimiento
            print(f'  Cota inferior con interpolación lineal {max(0., cota.min()):.8f} R')
    print(f'Holgura mínima muestreada {minimo:.8f} R')
    if minimo <= args.margen + 1e-10:
        sys.exit('La holgura muestreada no supera el margen pedido.')


if __name__ == '__main__':
    try:
        ejecutar()
    except (OSError, ValueError, KeyError, IndexError, TypeError) as error:
        sys.exit(f'No se pudo medir el cruce. {error}')
