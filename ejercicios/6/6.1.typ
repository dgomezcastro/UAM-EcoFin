#let titulo = none
#let contexto = [
  Cada $Delta t$ la acción multiplica su precio por $u$ con probabilidad $p$ o por $d$ con probabilidad $1-p$, independientemente de los pasos anteriores. Supón $S_0>0$ y $0<d<u$. El entero $k$ cuenta las subidas en los primeros $n$ pasos.
]

#let enunciado = [
  Comprobar que si $t = n Delta t$ entonces las probabilidades de alcanzar un estado concreto vienen dadas por
  $
    PP(S_t = S_0 u^k d^(n-k)) = binom(n, k) p^k (1-p)^(n-k).
  $
  Relacionar este resultado con la distribución binomial.
]
