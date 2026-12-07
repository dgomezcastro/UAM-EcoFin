// Las fórmulas y las referencias conservan los números impresos en los apuntes.
#let referencias-apuntes(doc) = {
  let ecuaciones = (
    "eq-unperiodo-putcall": "(4.4)", "eq-arbol-noarbitraje": "(6.6)",
    "eq-arbol-martingala": "(6.8)", "eq-BlackScholes-SDE": "(7.7)",
    "eq-BlackScholes-St-P": "(7.8)", "eq-BlackScholes-PDE": "(7.13)",
  )
  let referencias = (
    "eq-bonocuponfijo": "(3.1)", "def-bonocuponcero": "Definición 2.1",
    "eq-bonolibor": "(3.2)", "example-arbitrage-forward": "Sección 3.2.1",
    "eq-unperiodo-2states": "(4.1)", "thm-unperiodo-sistema-completitud": "Teorema 5.3",
    "eq-arbol": "(6.1)", "eq-arbol-americana": "(6.10)", "eq-arbol-call": "(6.9)",
    "thm-arbol-call": "Teorema 6.11", "eq:arbol-autofinanciacion": "(6.5)",
    "eq-BlackScholes-call": "(7.12)",
  )
  show ref: it => {
    let clave = str(it.target)
    if clave == "ex-blackscholes-call-riskfreemeasure" {
      link(<ej-7.7>)[Ejercicio 7.7]
    } else if clave == "sec-TAE" {
      link(<apendice-b>)[Apéndice B]
    } else if clave in ecuaciones {
      link(it.target, ecuaciones.at(clave))
    } else if clave in referencias {
      referencias.at(clave)
    } else {
      it
    }
  }
  show math.equation.where(block: true): it => {
    let clave = str(it.at("label", default: ""))
    if clave in ecuaciones {
      set math.equation(numbering: (..) => ecuaciones.at(clave))
      math.equation(block: true, it.body)
    } else {
      it
    }
  }
  doc
}

#let por-capitulos(ejercicio) = [
= Capítulo 1 · Introducción

#ejercicio("1.1")

= Capítulo 2 · Nociones básicas de aritmética financiera

#ejercicio("2.1")

#ejercicio("2.2")

#ejercicio("2.3")

#ejercicio("2.4")

= Capítulo 3 · Instrumentos y mercados financieros

#ejercicio("3.1")

#ejercicio("3.2")

#ejercicio("3.3")

#ejercicio("3.4")

#ejercicio("3.5")

#ejercicio("3.6")

= Capítulo 4 · Modelo binomial: un solo activo con dos posibles estados

#ejercicio("4.1")

#ejercicio("4.2")

#ejercicio("4.3")

#ejercicio("4.4")

= Capítulo 5 · Otros modelos de un periodo de tiempo

#ejercicio("5.1")

#ejercicio("5.2")

#ejercicio("5.3")

#ejercicio("5.4")

= Capítulo 6 · Modelo de varios periodos temporales: árbol binomial

#ejercicio("6.1")

#ejercicio("6.2")

#ejercicio("6.3")

#ejercicio("6.4")

#ejercicio("6.5")

#ejercicio("6.6")

#ejercicio("6.7")

#ejercicio("6.8")

#ejercicio("6.9")

#ejercicio("6.10")

#ejercicio("6.11")

= Capítulo 7 · Modelo en tiempo continuo: Black-Scholes

#ejercicio("7.1")

#ejercicio("7.2")

#ejercicio("7.3")

#ejercicio("7.4")

#ejercicio("7.5")

#ejercicio("7.6")

#ejercicio("7.7")

#ejercicio("7.8")

#ejercicio("7.9")

= Apéndice B · Tasa anual equivalente: TAE <apendice-b>

#ejercicio("B.1")
]
