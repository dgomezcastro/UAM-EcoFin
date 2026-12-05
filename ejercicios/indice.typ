// El número de la edición de referencia identifica el fichero compartido.
#let ficha(numero) = {
  let capitulo = numero.split(".").first()
  import (capitulo + "/" + numero + ".typ") as ejercicio
  ejercicio
}

// Presentación completa de la ficha para los apuntes y el solucionario.
#let enunciado-completo(datos) = [
  #datos.contexto

  #datos.enunciado
]
