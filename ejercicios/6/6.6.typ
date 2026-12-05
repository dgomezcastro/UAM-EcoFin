#let titulo = none
#let contexto = [
  El árbol tiene $N$ pasos de duración $T/N$. En cada paso la acción sin dividendos multiplica su precio por $u$ o $d$ y el bono por $e^(r T/N)$. La _call_ europea paga $(S_T-K)_+$ únicamente en el vencimiento.
]

#let enunciado = [
  + Valorar una opción _call_ europea donde
    $
      S_0 = 1, u=1.2, d=0.9, K=1, r=0, T=1, N = 2
    $
  + Escribir un programa que permita valorar opciones europeas de manera automática.
]
