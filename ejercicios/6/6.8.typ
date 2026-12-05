#let titulo = none
#let contexto = [
  La acción sin dividendos multiplica su precio por $u$ o $d$ cada $T/N$ años, y el bono por $e^(r T/N)$. La _call_ americana permite cobrar $(S_t-K)_+$ en cualquier fecha del árbol. Si ejercer y continuar valen lo mismo, ambas decisiones son óptimas.
]

#let enunciado = [
  + Valorar una opción _call_ americana donde
    $
      S_0 = 1, u=1.2, d=0.9, K=1, r=0, T=1, N = 2
    $
  + Escribir un programa que permita calcular el valor de una opción americana en función de $(K, r, N, u, d)$.
  + Además, dibujar el árbol y señalar en rojo en qué estados la opción se ha ejercido, es decir cuando $V_t = phi.alt(S_t)$.
    A este valor se le llama a veces "frontera libre".
]
