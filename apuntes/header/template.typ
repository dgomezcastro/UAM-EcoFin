#import "math.typ": *
#import "../../ejercicios/indice.typ": ficha, enunciado-completo

#import "@preview/itemize:0.2.0" as el

#import "@preview/diagraph:0.3.7": *

#import "@preview/ilm:2.1.1": *

#import "@preview/theorion:0.6.0": *
// #import cosmos.simple: *
#import cosmos.fancy: *
// #import cosmos.rainbow: *
// #import cosmos.clouds: *

#import "@preview/headcount:0.1.0": *

#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.1": *

#let (example-counter, example-box, example, show-example) = make-frame(
  "example",
  theorion-i18n-map.at("example"),
  counter: theorem-counter,
  render: fancy-box.with(
    get-border-color: _ => yellow.darken(50%),
    get-body-color: _ => yellow.lighten(90%),
    get-symbol: get-quaternary-symbol,
  ),
)

#let (theorem-counter, theorem-box, theorem, show-theorem) = make-frame(
  "example",
  theorion-i18n-map.at("theorem"),
  counter: theorem-counter,
  render: fancy-box.with(
    get-border-color: _ => red.darken(20%),
    get-body-color: _ => red.lighten(90%),
    get-symbol: get-quaternary-symbol,
  ),
)

#let (lemma-counter, lemma-box, lemma, show-lemma) = make-frame(
  "example",
  theorion-i18n-map.at("lemma"),
  counter: theorem-counter,
  render: fancy-box.with(
    get-border-color: _ => blue,
    get-body-color: _ => blue.lighten(90%),
    get-symbol: get-quaternary-symbol,
  ),
)

#let (proposition-counter, proposition-box, proposition, show-proposition) = make-frame(
  "example",
  theorion-i18n-map.at("proposition"),
  counter: theorem-counter,
  render: fancy-box.with(
    get-border-color: _ => blue,
    get-body-color: _ => blue.lighten(90%),
    get-symbol: get-quaternary-symbol,
  ),
)

#let (corollary-counter, corollary-box, corollary, show-corollary) = make-frame(
  "example",
  theorion-i18n-map.at("corollary"),
  counter: theorem-counter,
  render: fancy-box.with(
    get-border-color: _ => blue,
    get-body-color: _ => blue.lighten(90%),
    get-symbol: get-quaternary-symbol,
  ),
)

#let (exercise-counter, exercise-box, exercise, show-exercise) = make-frame(
  "exercise",
  theorion-i18n-map.at("exercise"),
  inherited-levels: 1,
  render: fancy-box.with(
    get-border-color: _ => luma(130),
    get-body-color: _ => luma(245),
    get-symbol: get-quaternary-symbol,
  ),
)

#let ejercicio-apuntes(numero, ..opciones) = {
  let datos = ficha(numero)
  let cuerpo = enunciado-completo(datos)
  if datos.titulo == none {
    exercise(..opciones, cuerpo)
  } else {
    exercise(..opciones, datos.titulo, cuerpo)
  }
}

#let apuntes(doc, title: none, author: none, date: none, abstract: none, bibliography: none, lang: "es") = {
  show: show-theorion
  show: show-example
  show: show-exercise
  set-inherited-levels(1)
  set-theorion-numbering("1.1")

  // set page(paper: "a4")
  // set heading(numbering: "1.1")

  show: ilm.with(
    title: title,
    authors: author,
    date: date,
    abstract: abstract,
    bibliography: bibliography,
    figure-index: (enabled: false),
    table-index: (enabled: false),
    listing-index: (enabled: false),
    footer: "page-number-center",
    table-of-contents: outline(depth: 2),
    raw-text: (font: "FiraCode Nerd Font", size: 9pt),
  )

  set text(lang: lang)
  set page(paper: "a4")
  set heading(numbering: "1.1.1")
  // set enum(numbering: chapter-item-numbering, full: true)

  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)
  // #set heading(numbering: (first, ..nums) => numbering("1.", ..nums))
  set figure(numbering: dependent-numbering("1.1"))
  show heading: reset-counter(counter(figure.where(kind: image)))
  show heading: reset-counter(counter(figure.where(kind: table)))
  show heading: reset-counter(counter(figure.where(kind: "code")))

  // 1. Setup equation numbering and remove the "Equation" prefix
  set math.equation(numbering: dependent-numbering("(1.1)"), supplement: none)
  show heading: reset-counter(counter(math.equation))

  // 2. Hide numbering for unlabeled equations
  show math.equation: it => {
    if it.block and not it.has("label") and it.numbering != none [
      #counter(math.equation).update(v => v - 1)
      #math.equation(it.body, block: true, numbering: none)
    ] else {
      it
    }
  }

  // 3. (Optional) Enclose references in parentheses if your template doesn't do it
  show ref: it => {
    let el = it.element
    if el != none and el.func() == math.equation {
      // This retains the correct context and makes it clickable!
      link(el.location(), [#it])
    } else {
      it
    }
  }
  show: codly-init.with()
  codly(languages: codly-languages)

  doc
}

#let code-block(body, caption: none) = {
  figure(
    body,
    supplement: "Código",
    kind: "code",
    caption: caption,
  )
}

#import "@preview/algo:0.3.6": algo, comment, d, i
#let algo-block(body, caption: none) = {
  show table.cell.where(y: 0): it => {
    // ilm and algo have an incompatibility
    // Disable the smcp OpenType feature that smallcaps enables
    text(features: ("smcp": 0), it)
  }

  figure(
    body,
    supplement: "Algoritmo",
    kind: "algo",
    caption: caption,
  )
}
