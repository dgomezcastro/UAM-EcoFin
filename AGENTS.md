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

Si una edición cambia esos números, ajusta las fichas afectadas y sus llamadas en los capítulos, las diapositivas (las llamadas a `#ejercicio-apuntes` y `#para-casa`, y la tabla `_referencias-apuntes` de `diapositivas/tema.typ`, que da el número de las ecuaciones, definiciones y secciones que citan las fichas) y el solucionario.

## Diapositivas de clase

El tema de Touying y los bloques `#ejercicio-apuntes`, `#definicion`, `#para-casa` y `#notebook` se mantienen en `diapositivas/tema.typ`. Cada `diapositivas/semana-NN.typ` usa `=` para la semana, `==` para cada una de sus tres clases y `===` para cada diapositiva. Compila una semana con `diapositivas/compilar.sh 5` y el curso completo con `diapositivas/compilar.sh`. Usa `HANDOUT=true` para la versión sin animaciones.

Los PDF compilados de los apuntes, los ejercicios y las diapositivas quedan fuera del control de versiones. En cada push a `main`, deja que GitHub Actions los genere y los publique como archivos adjuntos de la release.

En clase se plantean como ejercicios únicamente los de los apuntes. Si hace falta práctica adicional, preséntala como `#ejemplo` o en el texto. La ubicación de la llamada al ejercicio en el **capítulo** determina cómo llevarlo a las diapositivas:

- **En medio del texto.** Enuncia el ejercicio con `#ejercicio-apuntes("6.5")` en la diapositiva correspondiente. Este bloque importa el enunciado de la ficha de los apuntes y lo rotula con su número del PDF, así que no se reescribe el enunciado en la diapositiva. Si no cabe, reduce la letra con `tam` (por ejemplo, `#ejercicio-apuntes("4.3", tam: 0.75em)`). El ejercicio se resuelve en clase, pero la solución no va en las diapositivas.
- **Al cierre de una sección.** Reserva el ejercicio para casa. En la última diapositiva de la clase que cubre ese contenido, utiliza `=== Ejercicios para casa` y `#para-casa`. Cada entrada contiene únicamente el número del PDF (por ejemplo, «Ejercicio 6.6») y una descripción de una línea.

Las diapositivas no contienen soluciones de los ejercicios de los apuntes: ni soluciones completas, ni esbozos, ni pistas, ni comprobaciones numéricas, ni diapositivas «…: solución». Tras el enunciado puede seguir la teoría que el capítulo desarrolla a continuación, pero no la resolución.

Para clasificar un ejercicio, lee qué viene después de su llamada. Omite las etiquetas, los comentarios y los demás ejercicios consecutivos. Si lo siguiente es un encabezado de cualquier nivel o el final del capítulo, el ejercicio cierra la sección. Si le sigue texto, una definición o un ejemplo, se resuelve en clase. Revisa esta clasificación cuando cambie la estructura de los apuntes.

## Soluciones del profesorado

El repositorio privado del profesorado suele estar en `../UAM-EcoFin-soluciones/`. Su `ecofin-soluciones.typ` reúne las respuestas por capítulo y número de los apuntes. [Repositorio de soluciones](https://github.com/dgomezcastro/UAM-EcoFin-soluciones).

Las soluciones no se proyectan en clase: el solucionario es la referencia del profesorado para resolver en la pizarra los ejercicios que van en medio del texto. Si detectas un error, avisa para que la corrección llegue también al material del profesorado.
