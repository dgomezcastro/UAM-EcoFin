// Cada bloque se utiliza tanto en los apuntes como en la semana 1.
#let libro = [
  En negociación continua, los inversores introducen órdenes a través de sus intermediarios. Los creadores de mercado también pueden ofrecer compra y venta. El libro ordena esas propuestas por precio. Supongamos que en una acción ficticia hay estas órdenes pendientes:

  #align(center, table(
    columns: 4, align: right,
    table.header([*Acciones*], [*Compra (€)*], [*Venta (€)*], [*Acciones*]),
    [100], [99,90], [100,10], [80],
    [200], [99,85], [100,15], [150],
  ))

  El *bid* es la compra más alta (99,90 €) y el *ask* la venta más baja (100,10 €). La *horquilla* es 100,10 − 99,90 = *0,20 € por acción*.

  Un comprador mejora su oferta a 99,95 €. El _ask_ sigue en 100,10 € y la horquilla baja a 0,15 €. Si después una compra consume las 80 acciones a 100,10 €, el siguiente _ask_ es 100,15 €. Con el mismo _bid_, la horquilla vuelve a 0,20 €.

  #text(size: 0.78em)[#link("https://www.bolsasymercados.es/dam/descargas/exchange/renta-variable/modelo-mercado-acciones-y-derechos-es.pdf#page=26")[BME, _Modelo de mercado de acciones_, reglas de negociación continua].]
]

#let pantalla = [
  En una ficha de acciones como la de Bloomberg, durante la sesión suele destacarse la última operación comunicada (_last_). Al cierre puede mostrarse el precio de cierre. Comprueba la sesión y la hora del dato: la ficha puede indicar un retardo.

  Volvamos al libro inicial. Imagina que la pantalla marca *99,96 €* por la última operación. El punto medio de las órdenes actuales es *100,00 €*, a mitad de camino entre 99,90 y 100,10 €.

  - *Orden de mercado.* Si el libro sigue igual y tu orden se cruza con él, compras una acción a 100,10 € o vendes una a 99,90 €. Comprar y revender inmediatamente cuesta 0,20 € por acción antes de comisiones. El precio puede cambiar mientras llega la orden.
  - *Orden limitada.* Si quieres comprar a 99,96 € como máximo, puedes poner ese límite. La orden puede quedar pendiente hasta que un vendedor lo acepte. Para vender, el límite fija el mínimo que aceptarías.

  #text(size: 0.78em)[#link("https://www.bloomberg.com/quote/AAPL:US")[Bloomberg, ficha de Apple] · #link("https://www.investor.gov/introduction-investing/general-resources/news-alerts/alerts-bulletins/investor-bulletins-14")[SEC, _Understanding Order Types_].]
]
