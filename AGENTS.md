# Guía de trabajo de UAM-EcoFin

Este repositorio reúne los materiales de Economía y Finanzas Matemáticas de la Universidad Autónoma de Madrid. Los apuntes y las diapositivas se escriben en español con Typst. El [programa del curso](README.md) relaciona las 15 semanas con sus temas y cuadernos de Julia en Pluto.

## Apuntes y numeración de los ejercicios

Cada enunciado se edita en `ejercicios/<capítulo>/<número>.typ`. Por ejemplo, el ejercicio 6.6 está en `ejercicios/6/6.6.typ`. El capítulo lo incorpora con `#ejercicio-apuntes("6.6")` y el solucionario importa la misma ficha. El cuaderno de ejercicios usa el orden de `ejercicios/cuaderno.typ`; al añadir una ficha, inclúyela también allí.

| Archivo en `apuntes/chapters/` | Capítulo de los apuntes |
| --- | --- |
| `00-intro.typ` | 1 |
| `01-nociones.typ` | 2 |
| `02-instrumentos.typ` | 3 |
| `03-modelos-un-paso.typ` | 4 (modelo binomial) y 5 (otros modelos de un periodo) |
| `04-modelos-arbol.typ` | 6 |
| `05-modelos-continuo.typ` | 7 |
| `06-repaso-estadistica.typ` | Apéndice A |
| `07-tae.typ` | Apéndice B |

Los ejercicios tienen un contador propio que empieza en 1 en cada capítulo y apéndice. Desde la raíz, compila los apuntes y comprueba los números impresos:

```sh
typst compile --root . ejercicios/ejercicios.typ
typst compile --root . apuntes/ecofin.typ
pdftotext -layout apuntes/ecofin.pdf - | rg '^\s*Ejercicio [0-9A-Z]+\.[0-9]+'
```

Si una edición cambia esos números, ajusta las fichas afectadas y sus llamadas en los capítulos, las referencias de las diapositivas y las del solucionario.

## Diapositivas de clase

El tema de Touying y los bloques `#ejercicio`, `#definicion`, `#para-casa` y `#notebook` se mantienen en `diapositivas/tema.typ`. Cada `diapositivas/semana-NN.typ` usa `=` para la semana, `==` para cada una de sus tres clases y `===` para cada diapositiva. Compila una semana con `diapositivas/compilar.sh 5` y el curso completo con `diapositivas/compilar.sh`. Usa `HANDOUT=true` para la versión sin animaciones. Los PDF compilados de las diapositivas quedan fuera del control de versiones.

En clase se plantean como ejercicios únicamente los de los apuntes. Si hace falta práctica adicional, preséntala como `#ejemplo` o en el texto. La ubicación de la llamada al ejercicio en el **capítulo** determina cómo llevarlo a las diapositivas:

- **En medio del texto.** Enuncia el ejercicio con `#ejercicio` en la diapositiva correspondiente. Resuélvelo en esa misma diapositiva o en la siguiente, identificada como solución.
- **Al cierre de una sección.** Reserva el ejercicio para casa. En la última diapositiva de la clase que cubre ese contenido, utiliza `=== Ejercicios para casa` y `#para-casa`. Cada entrada contiene únicamente el número del PDF (por ejemplo, «Ejercicio 6.6») y una descripción de una línea.

Para clasificar un ejercicio, lee qué viene después de su llamada. Omite las etiquetas, los comentarios y los demás ejercicios consecutivos. Si lo siguiente es un encabezado de cualquier nivel o el final del capítulo, el ejercicio cierra la sección. Si le sigue texto, una definición o un ejemplo, se resuelve en clase. Revisa esta clasificación cuando cambie la estructura de los apuntes.

## Soluciones del profesorado

El repositorio privado del profesorado suele estar en `../UAM-EcoFin-soluciones/`. Su `ecofin-soluciones.typ` reúne las respuestas por capítulo y número de los apuntes. [Repositorio de soluciones](https://github.com/dgomezcastro/UAM-EcoFin-soluciones).

La solución proyectada en clase puede abreviarse para que quepa en la diapositiva. Conserva el planteamiento, los pasos y los resultados numéricos del solucionario. Si detectas un error, avisa para que la corrección llegue también al material del profesorado.
