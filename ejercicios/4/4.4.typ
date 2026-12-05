#let titulo = [Paridad _put-call_]
#let contexto = [
  La _call_ y la _put_ se ejercen solo en $T$, sobre la misma acción sin dividendos y con el mismo precio de ejercicio $K$. La _call_ paga $(S_T-K)_+$. Bajo $QQ$, los pagos se valoran por su esperanza descontada al tipo continuo $r$.
]

#let enunciado = [
  Una opción de venta, o _put_, europea tiene _payoff_ $P_T = (K - S_T)_+$. Utilizar la medida de riesgo neutro $QQ$ para demostrar la siguiente relación, conocida como _paridad put-call_
  $
    C_0 - P_0 & = S_0 - e^(-r T) K.
  $<eq-unperiodo-putcall>
]
