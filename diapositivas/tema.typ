// LTeX: language=es
//
// Tema de las diapositivas de Economía y Finanzas Matemáticas.
//
// Basado en el tema Metropolis de touying, con una paleta más sobria
// (azul pizarra y cobre), la barra de progreso bajo el título de cada
// diapositiva, portadas con panel lateral y bloques propios para
// definiciones, teoremas, ejemplos y ejercicios. Texto en Fira Sans y
// matemáticas en Fira Math, que está diseñada a partir de Fira Sans.
//
// Estructura (un único taco, ver diapositivas.typ):
//
//   = Título de la semana        // portada de la semana («Semana n»)
//   #notebook(...)[...]          // (opcional) aparece en la portada de la semana
//   == Título de la clase        // portada de la clase («Clase k»)
//   === Título de diapositiva    // diapositiva normal
//   Contenido...
//
// Se compila desde la raíz del repositorio con `diapositivas/compilar.sh`.

#import "@preview/touying:0.8.0": *
#import themes.metropolis: metropolis-theme
#import "@preview/cetz:0.5.3"
#import "@preview/lilaq:0.6.0" as lq
#import "../ejercicios/indice.typ": ficha

// ---------------------------------------------------------------------------
// Paleta
// ---------------------------------------------------------------------------

#let tinta = rgb("#1d2b3a") // azul pizarra: cabeceras y texto
#let acento = rgb("#b0601e") // cobre: énfasis y barra de progreso
#let acento-claro = rgb("#e7d9c6")
#let fondo = rgb("#fbfaf7") // marfil muy claro
#let gris = rgb("#5f6b76")
#let azul = rgb("#2b5c8a")
#let verde = rgb("#2f6f5e")
#let rojo = rgb("#a23b3b")

/// Colores para series de gráficas, en orden.
#let paleta = (azul, acento, verde, rojo, gris)

// ---------------------------------------------------------------------------
// Notación (la misma que en las notas)
// ---------------------------------------------------------------------------

#let Normal = $op("N")$
#let trans = $sans(T)$
#let var = $op("Var")$
#let cov = $op("Cov")$
#let corr = $op("Corr")$
#let sign = $op("signo")$

#let repo = "https://github.com/dgomezcastro/UAM-EcoFin"

// ---------------------------------------------------------------------------
// Contadores de semana y clase
// ---------------------------------------------------------------------------

#let _semana = counter("semana")
#let _clase = counter("clase")

// Al compilar una sola semana (`--input semana=n`) la numeración empieza en n.
#let _desfase = int(sys.inputs.at("semana", default: "1")) - 1
#let _num-semana() = _semana.get().first() + _desfase

#let _dos-cifras(n) = if n < 10 { "0" + str(n) } else { str(n) }

#let _rotulo(cuerpo, color: acento, size: 0.62em) = text(
  size: size,
  fill: color,
  tracking: 0.14em,
  weight: "medium",
  upper(cuerpo),
)

// Encabezados de nivel `nivel` situados entre la semana actual y la siguiente.
#let _hijos-de-semana(nivel) = {
  let semanas = query(heading.where(level: 1).before(here()))
  if semanas.len() == 0 { return () }
  let sel = heading.where(level: nivel).after(semanas.last().location())
  // Hasta la semana siguiente (no hasta el siguiente `==`, que dejaría solo la primera clase).
  let siguientes = query(heading.where(level: 1).after(here()))
  if siguientes.len() > 0 { sel = sel.before(siguientes.first().location(), inclusive: false) }
  let vistos = ()
  let res = ()
  for h in query(sel) {
    if h.location() in vistos { continue }
    vistos.push(h.location())
    res.push(h)
  }
  res
}

// Último encabezado de nivel ≤ `nivel` en la página actual o antes. Hace lo mismo que
// `utils.current-heading` de touying, que filtra *todos* los encabezados del documento
// en cada página (coste cuadrático: con el curso entero, la compilación pasaba de
// segundos a minutos y de cientos de MB a GB). Aquí bastan `before`/`after`, que
// resuelve Typst. Los encabezados de la misma página pueden quedar detrás de
// `here()` (la cabecera se coloca antes que el cuerpo), de ahí el segundo bucle.
#let _encabezado-actual(nivel) = {
  let sel = range(2, nivel + 1).fold(heading.where(level: 1), (s, k) => s.or(heading.where(level: k)))
  let pagina = here().page()
  let actual = query(sel.before(here())).at(-1, default: none)
  for h in query(sel.after(here())) {
    if h.location().page() != pagina { break }
    actual = h
  }
  actual
}

// ---------------------------------------------------------------------------
// Diapositivas
// ---------------------------------------------------------------------------

#let _barra(fraccion) = block(width: 100%, height: 2pt, spacing: 0pt, {
  place(box(width: 100%, height: 2pt, fill: acento-claro))
  place(box(width: calc.clamp(fraccion, 0, 1) * 100%, height: 2pt, fill: acento))
})

// Barra de progreso de la clase actual: se reinicia en cada clase (`==`).
// Se mide con el contador de diapositivas de touying (las animaciones de una
// misma diapositiva no la hacen avanzar), desde la portada de la clase hasta
// el siguiente encabezado de clase o de semana (o el final del documento).
// Fuera de una clase (p. ej. el índice) muestra el progreso global.
// En la portada de una clase (`portada: true`) la barra está a cero.
#let _barra-progreso(self, portada: false) = context {
  if portada { return _barra(0) }
  let previas = query(heading.where(level: 2).before(here()))
  if previas.len() == 0 {
    return block(
      width: 100%,
      height: 2pt,
      spacing: 0pt,
      components.progress-bar(height: 2pt, self.colors.primary, self.colors.primary-light),
    )
  }
  let contador = utils.slide-counter
  let inicio = contador.at(previas.last().location()).first()
  let siguientes = query(heading.where(level: 1).or(heading.where(level: 2)).after(here()))
  let fin = if siguientes.len() > 0 {
    contador.at(siguientes.first().location()).first()
  } else {
    utils.last-slide-counter.final().first() + 1
  }
  _barra((contador.get().first() - inicio) / calc.max(1, fin - inicio - 1))
}

/// Diapositiva normal. Es la que se crea con `=== Título`.
#let slide(
  title: auto,
  align: auto,
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  if align != auto {
    self.store.align = align
  }
  let header(self) = {
    set std.align(top)
    block(
      width: 100%,
      fill: self.colors.secondary,
      inset: (x: 1.3em, top: 0.7em, bottom: 0.6em),
      spacing: 0pt,
      {
        set text(fill: self.colors.neutral-lightest, weight: "regular", size: 1.1em)
        if title != auto {
          utils.fit-to-width(grow: false, 100%, title)
        } else {
          context {
            let h = _encabezado-actual(self.slide-level)
            if h != none { utils.fit-to-width(grow: false, 100%, h.body) }
          }
        }
      },
    )
    _barra-progreso(self)
  }
  let footer(self) = {
    set std.align(bottom)
    set text(size: 0.5em, fill: gris)
    pad(
      x: 1.6em,
      bottom: 0.9em,
      components.left-and-right(
        utils.call-or-display(self, self.store.footer),
        utils.call-or-display(self, self.store.footer-right),
      ),
    )
  }
  let self = utils.merge-dicts(
    self,
    config-page(fill: self.colors.neutral-lightest, header: header, footer: footer),
  )
  let new-setting = body => {
    show: std.align.with(self.store.align)
    set text(fill: self.colors.neutral-darkest)
    show: setting
    body
  }
  touying-slide(
    self: self,
    config: config,
    repeat: repeat,
    setting: new-setting,
    composer: composer,
    ..bodies,
  )
})

// Portada con panel lateral oscuro: `izquierda` a la izquierda y, en el
// panel, un rótulo pequeño sobre una cifra grande.
#let _portada(self, izquierda, rotulo, cifra, tam: 5.5em) = {
  let panel = block(width: 100%, height: 100%, fill: self.colors.secondary, {
    place(left + top, block(width: 3pt, height: 100%, fill: self.colors.primary))
    std.align(center + horizon, stack(
      dir: ttb,
      spacing: 0.5em,
      text(size: 0.6em, fill: self.colors.primary-light, tracking: 0.3em, upper(rotulo)),
      text(size: tam, weight: "light", fill: self.colors.neutral-lightest, cifra),
    ))
  })
  grid(
    columns: (1fr, 30%),
    rows: 100%,
    pad(x: 2.4em, y: 1.8em, std.align(horizon, izquierda)),
    panel,
  )
}

/// Portada del curso.
#let title-slide(config: (:), extra: none, ..args) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(fill: self.colors.neutral-lightest, margin: 0em, header: none, footer: none),
    config,
  )
  let info = self.info + args.named()
  let izquierda = {
    _rotulo[Universidad Autónoma de Madrid]
    v(1.2em)
    block(text(size: 1.7em, weight: "regular", fill: self.colors.neutral-darkest, par(
      leading: 0.45em,
      justify: false,
      info.title,
    )))
    if info.subtitle != none {
      v(0.4em)
      text(size: 0.9em, fill: gris, info.subtitle)
    }
    v(0.9em)
    line(length: 3.5em, stroke: 2pt + self.colors.primary)
    v(0.9em)
    set text(size: 0.7em, fill: self.colors.neutral-darkest)
    if info.author != none { block(spacing: 0.6em, info.author) }
    if info.institution != none {
      block(spacing: 0.6em, text(fill: gris, info.institution))
    }
    if info.date != none {
      block(spacing: 0.6em, text(fill: gris, utils.display-info-date(self)))
    }
    if extra != none { block(spacing: 0.6em, extra) }
  }
  touying-slide(self: self, _portada(
    self,
    izquierda,
    [Curso],
    [26#text(fill: self.colors.primary)[/]27],
    tam: 3.4em,
  ))
})

/// Índice del curso: las semanas (encabezados `=`) en dos columnas.
#let indice-slide(title: [Programa del curso]) = slide(title: title, context {
  set par(justify: false)
  let vistos = ()
  let filas = ()
  for h in query(heading.where(level: 1)) {
    if h.location() in vistos { continue }
    vistos.push(h.location())
    let n = _semana.at(h.location()).first() + 1
    filas.push(link(h.location(), text(size: 0.75em, fill: acento, weight: "regular", _dos-cifras(n))))
    filas.push(link(h.location(), text(size: 0.66em, fill: tinta, h.body)))
  }
  let mitad = calc.ceil(filas.len() / 4) * 2
  let columna(fs) = grid(
    columns: (auto, 1fr),
    column-gutter: 0.8em,
    row-gutter: 0.75em,
    align: (right + horizon, left + horizon),
    ..fs,
  )
  grid(columns: (1fr, 1fr), column-gutter: 2em, columna(filas.slice(0, mitad)), columna(filas.slice(mitad)))
})

/// Portada de la semana. Se crea con `= Título de la semana` y muestra los
/// títulos de sus clases; el contenido que haya antes de la primera clase
/// aparece debajo.
#let new-section-slide(config: (:), level: 1, numbered: true, body) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config-page(fill: self.colors.neutral-lightest, margin: 0em, header: none, footer: none),
  )
  let izquierda = {
    _clase.update(0)
    _rotulo[Economía y Finanzas Matemáticas]
    v(1em)
    block(text(size: 1.45em, weight: "regular", fill: self.colors.neutral-darkest, par(
      leading: 0.45em,
      justify: false,
      // 0.715em: como `utils.display-current-heading`, que reduce así los encabezados de nivel 1.
      context text(size: 0.715em, _encabezado-actual(level).body),
    )))
    v(0.5em)
    line(length: 3.5em, stroke: 2pt + self.colors.primary)
    v(0.7em)
    context {
      let filas = ()
      for (k, h) in _hijos-de-semana(2).enumerate() {
        filas.push(_rotulo(size: 0.55em)[Clase #(k + 1)])
        filas.push(text(size: 0.75em, h.body))
      }
      grid(columns: (auto, 1fr), column-gutter: 1em, row-gutter: 0.75em, align: (right + horizon, left + horizon), ..filas)
    }
    if body != none and body != [] {
      v(0.9em)
      set text(size: 0.8em)
      body
    }
  }
  let cifra = context _dos-cifras(_num-semana())
  touying-slide(self: self, config: config, {
    _semana.step()
    _portada(self, izquierda, [Semana], cifra)
  })
})

/// Portada de la clase. Se crea con `== Título de la clase`.
#let new-subsection-slide(config: (:), level: 2, numbered: true, body) = touying-slide-wrapper(self => {
  let setting(body) = {
    _clase.step()
    set std.align(horizon)
    show: pad.with(x: 14%)
    _rotulo(context [Semana #_num-semana() · Clase #_clase.get().first()])
    v(0.5em)
    text(size: 1.5em, fill: self.colors.neutral-darkest, context _encabezado-actual(level).body)
    v(0.4em)
    _barra-progreso(self, portada: true)
    v(0.6em)
    text(fill: gris, body)
  }
  self = utils.merge-dicts(self, config-page(fill: self.colors.neutral-lightest))
  touying-slide(self: self, config: config, setting: setting, body)
})

/// Diapositiva destacada, con fondo oscuro.
#let focus-slide(config: (:), align: horizon + center, body) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config,
    config-common(freeze-slide-counter: true),
    config-page(fill: self.colors.secondary, margin: 3em),
  )
  touying-slide(self: self, config: config, setting: it => {
    set text(fill: self.colors.neutral-lightest, size: 1.4em)
    show math.equation: set text(fill: self.colors.neutral-lightest)
    std.align(align, it)
  }, body)
})

// ---------------------------------------------------------------------------
// Bloques
// ---------------------------------------------------------------------------

#let _bloque(color, etiqueta, relleno: true) = (..args) => {
  let pos = args.pos()
  let titulo = args.named().at("titulo", default: none)
  let cuerpo = if pos.len() >= 2 {
    titulo = pos.at(0)
    pos.at(1)
  } else { pos.at(0) }
  block(
    width: 100%,
    fill: if relleno { color.lighten(93%) } else { none },
    stroke: (left: 2.5pt + color),
    inset: (left: 0.85em, right: 0.8em, top: 0.55em, bottom: 0.65em),
    radius: (right: 3pt),
    above: 0.9em,
    below: 0.9em,
    {
      text(size: 0.62em, fill: color, tracking: 0.12em, weight: "semibold", upper(etiqueta))
      if titulo != none {
        h(0.6em)
        text(size: 0.8em, fill: color.darken(15%), weight: "medium", titulo)
      }
      v(0.35em)
      cuerpo
    },
  )
}

/// `#definicion[cuerpo]` o `#definicion[título][cuerpo]`. Igual para el resto.
#let definicion = _bloque(azul, "Definición")
#let teorema = _bloque(acento, "Teorema")
#let proposicion = _bloque(acento, "Proposición")
#let lema = _bloque(acento, "Lema")
#let corolario = _bloque(acento, "Corolario")
#let ejemplo = _bloque(verde, "Ejemplo")

// Las fichas de los ejercicios citan ecuaciones, definiciones, secciones y
// bibliografía de los apuntes, que no existen en las diapositivas. Se muestran
// con su número en el PDF de los apuntes (el mismo que usa el solucionario).
// Si cambia la numeración de los apuntes, hay que actualizar esta tabla.
#let _referencias-apuntes = (
  "def-bonocuponcero": "Definición 2.1",
  "eq-bonocuponfijo": "(3.1)",
  "example-arbitrage-forward": "Sección 3.2.1",
  "eq-unperiodo-2states": "(4.1)",
  "eq-arbol": "(6.1)",
  "eq-arbol-call": "(6.9)",
  "eq-arbol-americana": "(6.10)",
  "thm-arbol-call": "Teorema 6.11",
  "eq-BlackScholes-call": "(7.12)",
)
#let _citas-apuntes = (
  "hsiaBINOMIALOPTIONPRICING1983": "Hsia (1983)",
)
#let _clave(tabla, clave) = {
  if clave not in tabla {
    panic("Falta «" + clave + "» en las tablas de referencias de los apuntes (tema.typ)")
  }
  tabla.at(clave)
}

/// Ejercicio de los apuntes: el enunciado es el de su ficha
/// (`ejercicios/<capítulo>/<número>.typ`), rotulado con su número en
/// el PDF de los apuntes. `tam` reduce la letra si no cabe en la diapositiva.
///   #ejercicio-apuntes("6.9")
///   #ejercicio-apuntes("4.3", tam: 0.8em)
#let ejercicio-apuntes(numero, tam: 1em) = {
  let datos = ficha(numero)
  show ref: it => _clave(_referencias-apuntes, str(it.target))
  show cite: it => _clave(_citas-apuntes, str(it.key))
  set text(size: tam)
  _bloque(gris, "Ejercicio " + numero)(titulo: datos.titulo, datos.enunciado)
}
#let observacion = _bloque(gris, "Observación", relleno: false)
#let hipotesis = _bloque(azul, "Hipótesis")

/// Demostración (o esbozo) con el cuadrado final.
#let demostracion(titulo: [Demostración], cuerpo) = block(width: 100%, above: 0.8em, below: 0.8em, {
  text(style: "italic", fill: gris, titulo + [.])
  h(0.4em)
  cuerpo
  h(1fr)
  text(fill: gris, $square$)
})

/// Fórmula o idea clave, centrada y enmarcada.
#let destacado(cuerpo) = std.align(center, block(
  stroke: 1pt + acento,
  radius: 3pt,
  inset: (x: 1.1em, y: 0.7em),
  above: 0.9em,
  below: 0.9em,
  cuerpo,
))

/// Texto secundario (fuentes, aclaraciones).
#let nota(cuerpo) = text(size: 0.62em, fill: gris, cuerpo)

/// Enlace a un notebook de Pluto del repositorio.
#let notebook(archivo, descripcion) = link(repo + "/blob/main/pluto-notebooks/" + archivo, box(
  fill: acento-claro.lighten(50%),
  stroke: 0.6pt + acento,
  radius: 3pt,
  inset: (x: 0.6em, y: 0.4em),
  text(size: 0.75em, fill: tinta)[
    #text(fill: acento, weight: "semibold")[▶ Notebook]
    #h(0.4em) #descripcion #h(0.4em)
    #text(size: 0.85em, fill: gris, raw(archivo))
  ],
))

/// Ejercicios de los apuntes que cierran una sección: no se resuelven en
/// clase y se mencionan en la última diapositiva de la clase (ver AGENTS.md).
///   === Ejercicios para casa
///   #para-casa(
///     ("2.2", [La libreta: tipo efectivo e intereses del segundo año.]),
///     ("2.3", [Ordenar cuatro ofertas de tipos de interés.]),
///   )
#let para-casa(..ejercicios) = {
  text(fill: gris, size: 0.8em)[Ejercicios de los apuntes que no resolvemos en clase:]
  v(0.5em)
  grid(
    columns: (auto, 1fr),
    column-gutter: 0.9em,
    row-gutter: 0.85em,
    align: (left + top, left + top),
    ..ejercicios
      .pos()
      .map(((numero, descripcion)) => (
        text(fill: acento, weight: "medium")[Ejercicio #numero],
        descripcion,
      ))
      .flatten(),
  )
}

// ---------------------------------------------------------------------------
// Árboles
// ---------------------------------------------------------------------------

// Calcula la posición de cada nodo de un árbol dado como
//   nodo = contenido | (contenido, (etiqueta, nodo), (etiqueta, nodo), ...)
#let _arbol-layout(nodo, prof, hoja, ruta) = {
  if type(nodo) != array {
    return (nodos: ((ruta, prof, -hoja, nodo),), aristas: (), y: -hoja, hoja: hoja + 1)
  }
  let nodos = ()
  let aristas = ()
  let ys = ()
  let h = hoja
  for (k, rama) in nodo.slice(1).enumerate() {
    let (etiqueta, hijo) = rama
    let r = _arbol-layout(hijo, prof + 1, h, ruta + str(k))
    nodos += r.nodos
    aristas += r.aristas
    aristas.push((ruta, ruta + str(k), etiqueta))
    ys.push(r.y)
    h = r.hoja
  }
  let y = (ys.first() + ys.last()) / 2
  nodos.push((ruta, prof, y, nodo.at(0)))
  (nodos: nodos, aristas: aristas, y: y, hoja: h)
}

#let _dibujar-arbol(nodos, aristas, color-nodo: none) = {
  import cetz.draw: *
  let pos = (:)
  for (nombre, x, y, cuerpo) in nodos {
    pos.insert(nombre, (x, y))
    let c = if color-nodo == none { none } else { (color-nodo)(nombre) }
    content(
      (x, y),
      if c == none { cuerpo } else { text(fill: c, cuerpo) },
      name: nombre,
      padding: 0.12,
    )
  }
  for (a, b, etiqueta) in aristas {
    line(a + ".east", b + ".west", stroke: 0.7pt + gris)
    if etiqueta != none {
      let (xa, ya) = pos.at(a)
      let (xb, yb) = pos.at(b)
      let anc = if yb > ya + 0.01 { "south-east" } else if yb < ya - 0.01 { "north-east" } else { "south" }
      content(
        (a + ".east", 50%, b + ".west"),
        text(size: 0.75em, fill: acento, etiqueta),
        anchor: anc,
        padding: 0.1,
      )
    }
  }
}

/// Árbol general (no recombinante), dibujado de izquierda a derecha.
///
/// Ejemplo (modelo binomial de un periodo):
///   #arbol(($S_0$, ($p$, $u S_0$), ($1-p$, $d S_0$)))
///
/// - dx, dy: separación horizontal y vertical (en cm).
#let arbol(raiz, dx: 3.5, dy: 1.4) = {
  let r = _arbol-layout(raiz, 0, 0, "r")
  let nodos = r.nodos.map(((n, x, y, c)) => (n, x * dx, y * dy, c))
  cetz.canvas({
    _dibujar-arbol(nodos, r.aristas)
  })
}

/// Árbol binomial recombinante de `n` pasos.
///
/// - etiqueta: función `(j, i) => contenido` para el nodo del paso `j`
///   con `i` subidas (0 <= i <= j).
/// - sube, baja: etiquetas de las ramas (probabilidades). Se muestran solo
///   en el primer paso, salvo que `todas-las-ramas: true`.
/// - color-nodo: función `(j, i) => color | none` para destacar nodos.
#let arbol-binomial(
  n,
  etiqueta,
  sube: none,
  baja: none,
  todas-las-ramas: false,
  dx: 3,
  dy: 1.5,
  color-nodo: none,
) = {
  let nodos = ()
  let aristas = ()
  let nombre(j, i) = "n" + str(j) + "-" + str(i)
  for j in range(n + 1) {
    for i in range(j + 1) {
      nodos.push((nombre(j, i), j * dx, (2 * i - j) * dy / 2, etiqueta(j, i)))
      if j < n {
        let rotular = todas-las-ramas or j == 0
        aristas.push((nombre(j, i), nombre(j + 1, i + 1), if rotular { sube } else { none }))
        aristas.push((nombre(j, i), nombre(j + 1, i), if rotular { baja } else { none }))
      }
    }
  }
  let colorear = if color-nodo == none { none } else {
    nombre => {
      let (j, i) = nombre.slice(1).split("-").map(int)
      color-nodo(j, i)
    }
  }
  cetz.canvas({
    _dibujar-arbol(nodos, aristas, color-nodo: colorear)
  })
}

// ---------------------------------------------------------------------------
// Gráficas
// ---------------------------------------------------------------------------

/// `lq.diagram` con el estilo de la presentación. Por defecto la leyenda
/// va fuera, a la derecha del área de dibujo, para no tapar las curvas.
/// Esa leyenda no ocupa sitio en la maquetación: dentro de un `grid`, deja
/// hueco a la derecha o pásale `legend: (position: top + left)` (o similar).
#let grafica(..args) = {
  set text(size: 0.7em)
  set grid(row-gutter: 0.35em) // filas de la leyenda con sub/superíndices
  lq.diagram(cycle: paleta, legend: (position: (100% + 0.6em, 0%)), ..args)
}

// ---------------------------------------------------------------------------
// Tema
// ---------------------------------------------------------------------------

/// Aplica el tema a todo el documento.
#let tema(body) = {
  // Peso normal: Fira Math solo existe en ese peso, y así texto y
  // fórmulas tienen el mismo grosor.
  set text(lang: "es", font: "Fira Sans", weight: "regular", size: 20pt)
  show math.equation: set text(font: ("Fira Math", "New Computer Modern Math"), weight: "regular")
  set strong(delta: 200) // normal (400) -> seminegrita (600)
  set par(justify: true, leading: 0.6em)
  show raw: set text(font: ("Fira Mono", "DejaVu Sans Mono"), size: 0.85em)

  set list(marker: text(fill: acento, sym.bullet), indent: 0.3em)
  set enum(numbering: n => text(fill: acento, weight: "regular")[#n.], indent: 0.3em)
  set table(
    stroke: (x, y) => if y == 0 { (bottom: 0.7pt + tinta) } else { none },
    inset: (x: 0.7em, y: 0.4em),
  )
  show table.cell.where(y: 0): set text(weight: "regular")
  show table: it => block(stroke: (y: 1pt + tinta), it)
  show link: set text(fill: azul)
  set quote(block: true)
  show quote.where(block: true): it => block(
    stroke: (left: 2pt + acento-claro),
    inset: (left: 0.9em, y: 0.3em),
    text(size: 0.85em, style: "italic", fill: tinta.lighten(15%), it.body)
      + if it.attribution != none { linebreak() + h(1fr) + nota(it.attribution) },
  )

  show: metropolis-theme.with(
    aspect-ratio: "16-9",
    footer: context {
      if _semana.get().first() > 0 [Semana #_num-semana() · #_encabezado-actual(1).body]
    },
    footer-right: context [#utils.slide-counter.display() / #utils.last-slide-number],
    config-info(
      title: [Economía y Finanzas Matemáticas],
      subtitle: [Diapositivas de clase],
      author: [David Gómez-Castro],
      institution: [Departamento de Matemáticas · Universidad Autónoma de Madrid],
      date: [Curso 2026–2027],
    ),
    config-colors(
      primary: acento,
      primary-light: acento-claro,
      secondary: tinta,
      neutral-lightest: fondo,
      neutral-dark: tinta,
      neutral-darkest: tinta,
    ),
    config-page(margin: (top: 3.1em, bottom: 1.8em, x: 1.6em), header-ascent: 0%, footer-descent: 0%),
    config-common(
      slide-level: 3,
      slide-fn: slide,
      new-section-slide-fn: new-section-slide,
      new-subsection-slide-fn: new-subsection-slide,
      receive-body-for-new-section-slide-fn: true,
      handout: sys.inputs.at("handout", default: "false") == "true",
    ),
    // touying muestra `*texto*` con el método `alert`: color de acento y seminegrita. Le pasa el
    // propio elemento `strong`; se toma su contenido, porque su `delta` lo llevaría a negrita.
    config-methods(alert: (self: none, body) => text(
      fill: self.colors.primary,
      weight: "semibold",
      if body.func() == strong { body.body } else { body },
    )),
  )

  body
}
