#let titulo = [Precio de una _call_ europea como límite del modelo binomial]
#let enunciado = [
  Vamos a deducir @eq-BlackScholes-call como límite de @eq-arbol-call siguiendo a #cite(<hsiaBINOMIALOPTIONPRICING1983>, form: "prose").

  + Sea $J ~ "Binomial"(N,p)$. Observar que
    $
      op("B")(a; N, p) = PP(J >= a) = PP((J - mu_J) / sigma_J >= (a - mu_J)/sigma_J)
    $
    Nótese que $mu_J = p N$ y $sigma_J = sqrt(N p (1-p))$.

  + Tomar $u=e^(sigma sqrt(Delta t))$ y $d=e^(-sigma sqrt(Delta t))$. Usar el teorema central del límite para deducir que si $a^((N)), q^((N)), rho^((N))$ vienen dadas por el @thm-arbol-call entonces
  $
    op("B")(a^((N)); N, rho^((N))) -> op("N")(d_1) quad "y" quad op("B")(a^((N)); N, q^((N))) -> op("N")(d_2).
  $
  //#link("https://gregorygundersen.com/blog/2023/06/03/hsia-proof-black-scholes/")
]
