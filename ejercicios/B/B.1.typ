#let titulo = [TAE sin gastos]
#let contexto = [
  Considera un año con $f$ periodos de igual duración. El TIN $r$ está expresado en base anual y el interés se abona al final de cada periodo. La TAE es el tipo efectivo anual que reproduce la misma acumulación incluyendo los gastos que procedan.
]

#let enunciado = [
  Comprobar que,
  si no hay gastos, para calcular la TAE en tanto por uno a partir del TIN expresado también en tanto por uno se utiliza esta fórmula:
  $
    "TAE"=(1+r/f)^f-1
  $
  donde:
  - $r$ es el tipo de interés nominal TIN (mensual, semestral...) expresado en tanto por uno.
  - $f$ es la frecuencia de pagos/cobros de intereses: 1 (tipo anual), 2 (semestral), 3 (cuatrimestral), 4 (trimestral), 6 (bimestral), 12 (mensual).
  Cuando hay gastos, este valor es el llamado _tipo efectivo en la definición restringida_ (TEDR) en la #link("https://clientebancario.bde.es/pcb/es/menu-horizontal/productosservici/relacionados/tiposinteres/guia-textual/latae/tipo-efectivo-definicion-restringida.html")[web del Banco de España].

]
