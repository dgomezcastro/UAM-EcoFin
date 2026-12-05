#let titulo = [Forward rate agreement]
#let contexto = [
  Escribe $p(t,T)$ para el valor en $t$ de un euro pagadero en $T$. Valora el contrato desde el punto de vista de quien presta el nominal en $T_1$ y lo recupera con intereses en $T_2$.
]

#let enunciado = [
  En este contrato, en el que por convención se entra en $t = 0$, dos partes (prestamista o _lender_ y prestatario o _borrower_) acuerdan el préstamo de un principal $K$ con un tipo de interés $R^*$ en un periodo futuro $[T_1, T_2]$. Asumiendo que el tipo de composición es continuo, el _cash flow_ del prestamista es el siguiente:
  - A tiempo $T_1$: $-K$
  - A tiempo $T_2$: $K e^(R^* (T_2 - T_1))$.
  El _cash flow_ del prestatario es, por supuesto, el opuesto. Se pide:
  + Calcular el precio de este contrato, $Pi(t)$ para un tiempo $t < T_1$ dado en función del precio de cupón cero.
  + Demostrar que si $Pi(0) = 0$ entonces el tipo $R^*$ coincide con el tipo _forward_ con composición continua
    $
      R(0; T_1, T_2) := - (log p(0, T_2) - log p(0, T_1)) / (T_2 - T_1).
    $
]
