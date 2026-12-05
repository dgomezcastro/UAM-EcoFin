#import "../../apuntes/header/math.typ": Normal

#let titulo = [Precio de una _call_ europea a través de la medida libre de riesgo]
#let contexto = [
  Una _call_ europea sobre una acción sin dividendos paga $(S_T-K)_+$ en $T$. Supón $S_0,K,T,sigma>0$ y un tipo continuo constante $r$. Bajo la medida de riesgo neutro $QQ$, $W^QQ$ es un browniano estándar. La fórmula buscada es $C_0=S_0 Phi(d_1)-K e^(-r T)Phi(d_2)$, donde $Phi$ es la distribución normal estándar, $d_1=(log(S_0/K)+(r+sigma^2/2)T)/(sigma sqrt(T))$ y $d_2=d_1-sigma sqrt(T)$.
]

#let enunciado = [
  Sea $X_T := log(S_T / S_0) = (r - sigma^2/2)T + sigma W_T^QQ$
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

  + Sea $y = log(K / S_0)$. Descomponer esta integral en $(-oo,y]$ e $[y,+oo)$.

  + Reordenar términos para deducir @eq-BlackScholes-call.
]
