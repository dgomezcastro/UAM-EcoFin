#import "../../apuntes/header/math.typ": var

#let titulo = [Volatilidad de una cartera]
#let contexto = [
  Se mantienen hasta $T$ cantidades fijas $theta^((1))$ de la acción y $theta^((2))$ del bono. La acción multiplica su precio por $u$ o $d$ con probabilidades $p$ y $1-p$; el bono pasa de 1 a $e^(r T)$ con certeza.
]

#let enunciado = [
  La esperanza del valor final satisface
  $
    EE [V^(bold(theta))_T] = theta^((1)) EE [S_T] + theta^((2)) e^(r T) = theta^((1)) (p u S_0 + (1-p) d S_0) + theta^((2)) e^(r T).
  $
  Comprobar que
  $
    var (V_T)
    //= EE [(V_T - overline(V)_T)^2] = EE [(theta^((1)) (S_t - overline(S)_t))^2]
    = (theta^((1)))^2 var (S_T).
  $
  Con la misma inversión inicial $V_0 = theta^((1)) S_0 + theta^((2))$, podemos controlar el "riesgo" decidiendo cuánto invertimos en el "activo de riesgo" y cuánto en el activo seguro.

  Pensemos en el ejemplo más sencillo, donde $p=1/2$, $S_0 = 1$, $u = 2$, $d=1/2$ y $r = 0$.
  Supongamos que tenemos una cantidad inicial para invertir en una cartera de $V_0 = 1$. Escribir $theta^((2))$ en función de $theta^((1))$. Representar $EE[V_T]$ y $sqrt(var(V_T))$ en función de $theta^((1))$. Representar también los valores de $V_T$.

  ¿Qué sugiere esta gráfica?
]
