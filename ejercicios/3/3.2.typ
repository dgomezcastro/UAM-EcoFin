#let titulo = none
#let contexto = [
  Un bono de nominal uno fija cada cupón en $T_(i-1)$ y paga en $T_i$ el interés simple del periodo, $c_i=1/p(T_(i-1),T_i)-1$. En $T_n$ devuelve también el nominal. Aquí $p(t,T)$ es el precio de una unidad pagadera en $T$. Antes de la primera fijación, la identidad que se quiere justificar es $p_"var"(t)=p(t,T_0)$ para $t<=T_0$.
]

#let enunciado = [
  Deducir @eq-bonolibor directamente
  construyendo una cartera autofinanciada que reproduzca el precio del bono de tipo variable.
]
