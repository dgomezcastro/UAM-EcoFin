#import "indice.typ": ficha, enunciado-completo
#import "cuaderno.typ": referencias-apuntes, por-capitulos

#set document(title: "Economía y Finanzas Matemáticas · Ejercicios", author: "David Gómez-Castro")
#set text(lang: "es", size: 10.5pt)
#set page(paper: "a4", margin: (x: 22mm, y: 20mm), numbering: "1")
#set par(leading: 0.62em)
#set enum(spacing: 0.45em)
#let tinta = rgb("#183f55")
#show heading.where(level: 1): set text(size: 16pt, fill: tinta)
#show heading.where(level: 2): set text(size: 12.5pt, fill: tinta)
#show: referencias-apuntes

#let ejercicio(numero) = {
  let datos = ficha(numero)
  block(width: 100%, breakable: false)[
    #heading(level: 2, [Ejercicio #numero#if datos.titulo != none [ · #datos.titulo]])#label("ej-" + numero)
    #enunciado-completo(datos)
  ]
}

#text(size: 11pt, fill: tinta)[Universidad Autónoma de Madrid · Curso 2026–2027]
#v(0.35em)
#text(size: 23pt, weight: "bold")[Economía y Finanzas Matemáticas] \
#text(size: 17pt)[Ejercicios de los apuntes]
#v(0.35em)
David Gómez-Castro · #link("https://creativecommons.org/licenses/by-nc/4.0/")[CC BY-NC 4.0]

Los ejercicios siguen la numeración de los apuntes. El primer número indica el capítulo y el segundo, el orden del ejercicio dentro de ese capítulo.

#por-capitulos(ejercicio)

#bibliography("../apuntes/refs.bib", style: "harvard-cite-them-right", title: [Referencia citada])
