"""Comprueba las holguras de las copas y los flejes a lo largo de un giro completo.

Ejecutar con Python 3 y el HTML como argumento o en la carpeta de la demo.
Las cotas se expresan en radios del aro y cubren también los triángulos entre
vértices. Quedan fuera las uniones, los rodamientos y los contactos de soldadura.
"""
from cmath import exp
from itertools import combinations
from math import cos, hypot, pi, sin, sqrt, tan
from pathlib import Path
import re
import sys


def producto(a, b):
    # El plano radial y axial se representa con números complejos.
    return (a * b.conjugate()).real


def comprobar(texto):
    glsl = re.sub(r'\s+', '', texto.replace(r'\n', '\n'))

    def leer(molde):
        patron = re.escape(molde).replace('@', r'(\d*\.?\d+|\d+\.)')
        encontrado = re.search(patron, glsl)
        if not encontrado:
            raise ValueError(f'No se reconoce la fórmula {molde}')
        return tuple(map(float, encontrado.groups()))

    def tabla(nombre):
        bloque = re.search(nombre + r'\[16\]=float\[16\]\(([^)]+)\)', glsl)
        if not bloque:
            raise ValueError(f'Falta la tabla {nombre}')
        datos = list(map(float, bloque[1].split(',')))
        if len(datos) != 16 or min(datos) <= 0:
            raise ValueError(f'Tabla inválida {nombre}')
        return datos

    sitios, radios = tabla('sites'), tabla('radii')
    arco, curva = leer('ARC=@,CURVE=@')
    nodos, = leer('unitXY(TAU*float(node)/@)')
    ancho, cuadratico, lineal = leer('widthAt(floats){return@+@*sq(1.-s)+@*(1.-s)')
    espesor, reduccion = leer('vec2h=vec2(widthAt(s),@-@*s)')
    giro, = leer('floattilt=@*(1.-s)')
    union, = leer('widthAt(root)-@')
    esfera2, = leer('floath=sqrt(@-q*q)')
    altura, = leer('q*edge+(@-h)*axis')
    if 'P-=lip*radius*(' in glsl:
        rebaje, relieve = leer('P-=lip*radius*(@*edge-@*axis)')
    else:
        saliente, relieve = leer('P+=lip*radius*(@*edge+@*axis)')
        rebaje = -saliente
    tramo = glsl.split('elseif(kind==5){')[-1].split('elseif(kind==6){')[0]
    intervalo = re.search(r'mix\(([\d.]+),([\d.]+),(?:u|uv\.y)\)', tramo)
    if intervalo is None:
        raise ValueError('Falta el recorte del arco fijo junto a las raíces de los flejes')
    desde, hasta = map(float, intervalo.groups())
    radio_aro, tubo = leer('P=rr*@+N*@')
    cima, incremento, potencia = leer('floatw=@+@*pow(v,@)')
    inicio, largo = leer('P=vec3(w*d.x,-@-@*v,')
    leer('phase=lens.w+PI*float((id/(count/2))%2)')
    leer('root=s-radius*sin(tilt)/(ARC*CURVE)')
    leer('outer=outside(radial,phase+ARC*s+tilt)')
    leer('axis=along(radial,phase+ARC*s+tilt)')
    leer('center=weld+outer*radius')
    leer('returnr+CURVE*(outside(r,phase+ARC*s)-outside(r,phase))')
    if nodos % 4 != 2 or not 0 < arco <= pi or potencia < 1 or esfera2 <= 1:
        raise ValueError('Se modificó la simetría, el arco, la base o el casquete')
    if not 0 <= reduccion < espesor or not -1 < rebaje < 1:
        raise ValueError('El espesor o el canto quedan fuera del dominio previsto')
    if not 0 <= desde < hasta <= 1 or nodos < 6 or radio_aro <= tubo:
        raise ValueError('El arco fijo queda fuera del dominio previsto')

    alfa = pi / nodos
    sa, ca = sin(alfa), cos(alfa)
    fondo = altura - sqrt(esfera2)
    borde = altura - sqrt(esfera2 - 1)
    labio = borde + relieve
    copas = []
    for s, radio in zip(sitios, radios):
        inclinacion = giro * (1 - s)
        raiz = s - radio * sin(inclinacion) / (arco * curva)
        if not 0 <= raiz <= s <= 1:
            raise ValueError('Una copa quedó fuera del fleje')
        h = ancho + cuadratico * (1 - raiz)**2 + lineal * (1 - raiz) - union
        eje = exp(1j * (arco * s + inclinacion))
        soldadura = 1j * (curva - (curva + h) * exp(1j * arco * raiz))
        copas.append((soldadura - 1j * radio * eje, eje, radio))

    def sector(copa):
        # Durante una vuelta el punto alcanza una distancia radial mínima
        # de 1 menos su distancia al pivote. Su componente tangencial es fija.
        centro, eje, r = copa
        o = producto(centro, -1j * eje)
        a = producto(centro, eje)
        if a + fondo * r <= 0 or a + borde * r <= r * max(1., 1 - rebaje) * tan(alfa):
            raise ValueError('Cambió la geometría necesaria para acotar el sector')

        # Fijada la componente exterior, el peor caso está en el borde o el
        # labio. Su distancia al plano bisector es convexa en x = cos(ángulo).
        def margen(radio, axial):
            bajo, alto = -1., 1.
            for _ in range(56):
                x = (bajo + alto) / 2
                u = o + radio * x
                if ca * x * hypot(u, axial) < sa * u * sqrt(1 - x*x):
                    bajo = x
                else:
                    alto = x
            x = (bajo + alto) / 2
            return (1 - hypot(o + radio*x, axial)) * sa - radio * sqrt(1 - x*x) * ca

        return min(margen(r, a + borde*r), margen((1 - rebaje)*r, a + labio*r))

    def extremo(copa, normal):
        # Máxima proyección del casquete y del canto sobre la normal elegida.
        centro, eje, r = copa
        a = producto(eje, normal)
        b = abs(producto(-1j * eje, normal))
        q = min(1., b * sqrt(esfera2)) if a < 0 else 1.
        casquete = b * q + a * (altura - sqrt(esfera2 - q*q))
        return producto(centro, normal) + r * max(casquete, b * (1 - rebaje) + a * labio)

    # Las dos ramas de un mismo pivote giran como un solo cuerpo rígido.
    conjunto = copas + [(-c, -e, r) for c, e, r in copas]
    pares = []
    for i, j in combinations(range(len(conjunto)), 2):
        p, q = conjunto[i], conjunto[j]
        delta = q[0] - p[0]
        if not abs(delta):
            raise ValueError('Dos copas tienen el mismo centro')
        normal = delta / abs(delta)
        pares.append((-extremo(p, normal) - extremo(q, -normal), i + 1, j + 1))

    interno, i, j = min(pares)
    vecino, indice = min((2 * sector(c), k) for k, c in enumerate(copas, 1))
    alcance = 2 * curva * sin(arco / 2) + ancho + cuadratico + lineal
    fleje = 2 * ((1 - alcance) * sa - espesor * ca)

    # Cada pieza móvil cumple |X| cos(alfa) + Y sin(alfa) >= -ancho tangencial.
    # Sobre el pedestal la misma función alcanza su máximo arriba o abajo
    # por la convexidad de su ancho. La curvatura en Z no modifica esta cota.
    base = min(inicio * sa - cima * ca, (inicio + largo) * sa - (cima + incremento) * ca)
    max_copa = max(radios) * max(1., 1 - rebaje)

    # Los dos arcos fijos que llegan a cada pivote conservan una separación
    # tangencial mínima. El resto queda fuera de los planos del sector.
    lateral = (radio_aro - tubo) * sin(2 * alfa * min(desde, 1 - hasta))
    margen_arco = lateral - max_copa
    if margen_arco <= 0:
        # Si el tubo se prolonga, también podemos separar radialmente.
        # Acotamos su distancia al eje tangente de la raíz y después
        # proyectamos cada copa sobre su plano de abertura.
        angulo = 2 * alfa * max(hasta, 1 - desde)
        vano = max(abs(1 - radio_aro - tubo), abs(1 - (radio_aro - tubo) * cos(angulo)))
        distancia = hypot(vano, tubo)
        margen_arco = min(
            hypot(lateral, max(0., abs(producto(c, -1j * e)) - distancia))
            - r * max(1., 1 - rebaje) for c, e, r in copas
        )
    arcos = min(lateral - espesor, margen_arco, vecino / 2, fleje / 2)
    resultados = [
        (interno, f'Copas del mismo pivote, par {i} y {j}'),
        (vecino, f'Copas de pivotes vecinos, copa {indice}'),
        (fleje, 'Flejes de pivotes vecinos'),
        ((vecino + fleje) / 2, 'Copas y flejes de pivotes vecinos'),
        (base - max_copa, 'Copas y pedestal'),
        (base - espesor, 'Flejes y pedestal'),
        (arcos, 'Copas y flejes frente a los arcos fijos'),
    ]
    print(f'{int(nodos)} pivotes con {len(conjunto)} copas cada uno. Cotas para todo el ciclo.')
    for margen, nombre in resultados:
        print(f'{margen: .7f} R   {nombre}')
    return min(m for m, _ in resultados) > 1e-8


if __name__ == '__main__':
    if len(sys.argv) > 2:
        sys.exit('Ejecutá python3 comprobar.py con la ruta del HTML como único argumento.')
    ruta = Path(sys.argv[1]) if len(sys.argv) == 2 else Path(__file__).parent / 'index.html'
    try:
        if not comprobar(ruta.read_text(encoding='utf-8')):
            sys.exit('Hay una cota sin margen positivo. Revisá las piezas indicadas.')
    except (OSError, ValueError, ZeroDivisionError) as error:
        sys.exit(f'No se pudo verificar la geometría. {error}')
