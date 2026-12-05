# Economía y Finanzas Matemáticas

Universidad Autónoma de Madrid · David Gómez-Castro · [Guía docente 2026-2027](https://secretaria-virtual.uam.es/doa/consultaPublica/look%5bconpub%5dMostrarPubGuiaDocAs?entradaPublica=true&idiomaPais=es.ES&_anoAcademico=2026&_codAsignatura=16461)

**PDF del curso** · [Apuntes](https://github.com/dgomezcastro/UAM-EcoFin/releases/latest/download/ecofin.pdf) · [Ejercicios](https://github.com/dgomezcastro/UAM-EcoFin/releases/latest/download/ejercicios.pdf) · [Diapositivas](https://github.com/dgomezcastro/UAM-EcoFin/releases/latest/download/diapositivas-handout.pdf) · [Diapositivas con animaciones](https://github.com/dgomezcastro/UAM-EcoFin/releases/latest/download/diapositivas.pdf)

## Programa semanal

Los números de ejercicio coinciden con los de los apuntes y del cuaderno de ejercicios.

| Semana | Tema | En clase | Para casa | Cuadernos de Julia |
| ---: | --- | --- | --- | --- |
| 1 | Introducción al mercado financiero | — | — | [Lognormalidad](pluto-notebooks/log-normality.jl) |
| 2 | Tipos de interés, capitalización, préstamos, rentas y TAE | — | 2.1, 1.1, 2.2, 2.3, 2.4, B.1, 3.4, 3.5 | [Amortización de una hipoteca](pluto-notebooks/mortgage.jl) |
| 3 | Bonos, rendimientos y curva cupón cero | 3.1 | 3.2 | — |
| 4 | Acciones, contratos a plazo, permutas y opciones | — | 3.3 | — |
| 5 | Modelo binomial de un periodo, arbitraje y replicación | 4.2, 4.3 | 4.1 | [Valor de carteras](pluto-notebooks/oneperiod-portfolio.jl) |
| 6 | Valoración bajo la medida de riesgo neutro | 4.4 | 5.1 | [Medidas de riesgo neutro](pluto-notebooks/trinomial-riskfreemeasure.jl) |
| 7 | Modelo matricial de un periodo y mercados completos e incompletos | 5.3 | 5.2, 5.4 | — |
| 8 | Árboles binomiales, carteras y arbitraje. **Examen parcial** | 6.2, 6.3 | 6.1, 6.4 | — |
| 9 | Árbol de Jarrow–Rudd, medida de riesgo neutro y opciones europeas | 6.5 | 6.6 | [Call europea](pluto-notebooks/binomial-tree-call.jl) |
| 10 | Opciones americanas y ejercicio óptimo | 6.7, 6.9, 6.11 | 6.8, 6.10 | — |
| 11 | Paseos aleatorios y movimiento browniano | 7.1 | — | [Distribución de paseos aleatorios](pluto-notebooks/random-walk-density.jl) · [Límite browniano](pluto-notebooks/random-walk-limit.jl) |
| 12 | Cálculo de Itô | 7.2 | 7.3 | [Variación cuadrática](pluto-notebooks/brownian-dW-squared.jl) · [Itô y Stratonovich](pluto-notebooks/ito-v-stratonovich.jl) |
| 13 | Ecuaciones diferenciales estocásticas | — | 7.4, 7.5, 7.6 | [Euler–Maruyama](pluto-notebooks/euler-maruyama.jl) |
| 14 | Black–Scholes, valoración de opciones y volatilidad implícita | 7.7, 7.8 | 7.9 | [Límite del precio binomial](pluto-notebooks/binomial-tree-call-limit.jl) |
| 15 | Carteras en tiempo continuo (repaso de 7.7 y 7.9) | — | — | [Correlación entre acciones](pluto-notebooks/stock-correlation.jl) |

## Uso de los notebooks

Los notebooks del curso sirven para ilustrar algunos de los conceptos presentados. Están creados con `julia` y `Pluto.jl`. 
Cada notebook es un sólo archivo `.jl` (autocontenido) que puede descargar haciendo click en el link correspondiente y luego en el botón "Download raw".

Los notebooks se presentarán y explicarán en clase, pero es fácil descargarlos para experimentar en casa.

Para instalar `julia` y `Pluto.jl` (sólo es necesario hacerlo una vez):
1. Instalar `julia`: https://julialang.org/downloads/
1. Instalar `Pluto.jl`. En una terminal escribir
    ```
    julia -e "using Pkg; Pkg.add(\"Pluto\")"
    ```

Una vez instalado, podemos ejecutar `Pluto.jl` tantas veces como queramos para 
- Ejecutar `Pluto.jl`: En una terminal escribir
    ```
    julia -e "using Pluto; Pluto.run()"
    ```
    Esto abrirá un navegador con la interfaz gráfica de Pluto. Ahí podemos seleccionar el notebook que queramos de los que tenemos descargados.


Se puede crear una versión estática de los notebooks con 
```
julia -e "using PlutoSliderServer; PlutoSliderServer.export_directory(\".\", Export_output_dir=\"html/\")"
```
