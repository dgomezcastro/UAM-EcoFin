En Kalshi y Polymarket se negocian contratos sobre sucesos. Imaginemos esta pregunta: «¿Cerrará el barril de petróleo por encima de 80 dólares el día $T$?». El «Sí» cuesta hoy 0,40 dólares y paga 1 dólar si se cumple la condición o 0 en caso contrario.

Comparemos una posición larga en un futuro a 80 dólares por barril con la compra de un «Sí». Usamos el mismo precio de cierre $S_T$ y omitimos intereses. La tabla muestra ganancias en dólares antes de comisiones.

#align(center, table(
  columns: 3, align: right,
  table.header([*Cierre del barril*], [*Futuro por barril*], [*«Sí» por contrato*]),
  [79,00], [−1,00], [−0,40],
  [80,00], [0,00], [−0,40],
  [80,01], [+0,01], [+0,60],
  [90,00], [+10,00], [+0,60],
))

#link("https://kalshi.com/fee-schedule")[Kalshi] y #link("https://docs.polymarket.com/trading/fees")[Polymarket] cobran comisiones de negociación según el mercado y el tipo de orden. Si la compra del «Sí» lleva una comisión de 0,02 dólares, la ganancia pasa a 0,58 dólares si acierta y la pérdida a 0,42 si falla. Tanto el precio como la comisión del ejemplo son hipotéticos.
