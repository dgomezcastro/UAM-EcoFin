#import "../../header/math.typ": Normal

#let titulo = [Precio de una _call_ europea a través de la medida libre de riesgo]
#let enunciado = [
  Sea $X_T := log S_T / S_0 = (r - sigma^2/2)T + sigma W_T^QQ$
  + Comprobar que $X_T$ se distribuye respecto de $QQ$ como una normal $Normal(mu_T, sigma_T^2)$ donde $mu_T = (r - sigma^2/2)T$ y $sigma_T = sigma sqrt(T)$.
  + Deducir que
    $
      C_0
      //&= e^(-r T) EE^QQ [ (S_T - K)_+ ]
      // = e^(-r T) EE^QQ [(S_0 e^(X_t)- K)_+]
      //\
        & = e^(-r T) integral_(-oo)^(oo) (S_0 e^(x)-K)_+ phi(x; mu_T, sigma_T) dif x.
    $
    donde $phi(x; mu, sigma) = 1/sqrt(2 pi sigma^2) e^(-1/2 ((x-mu)/sigma)^2)$ es la función de densidad de una normal.

  + Sea $y = log K / S_0$. Descomponer esta integral en $(-oo,y]$ e $[y,+oo)$.

  + Reordenar términos para deducir @eq-BlackScholes-call.
]
