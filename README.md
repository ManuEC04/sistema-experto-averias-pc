# Sistema experto para el diagnóstico de averías en PC

Proyecto final de **Programación Declarativa** (MATCOM, Universidad de La Habana).

Sistema experto basado en reglas, hecho en SWI-Prolog, que a partir de lo que el
usuario cuenta del equipo (si enciende, si hay imagen, si suena, etc.) deduce cuál es
la avería más probable, explica por qué llegó a esa conclusión y recomienda una
solución. Hace solo las preguntas necesarias y nunca repite una.

## Cómo funciona (resumen)

- La **base de conocimiento** tiene los síntomas, las averías y sus soluciones.
- El **motor de inferencia** usa encadenamiento hacia atrás: prueba cada avería
  en orden y va comprobando sus síntomas (resolución SLD + backtracking).
- La ausencia de un síntoma se modela con **negación como fallo** (`\+`).
- Las respuestas se guardan en una **memoria de trabajo** dinámica para no repetir
  ninguna pregunta.

## Estructura

```
src/
  main.pl                programa principal, carga los demás
  base_conocimiento.pl   síntomas, averías y soluciones
  memoria_trabajo.pl     respuestas del usuario en la consulta actual
  motor.pl               comprueba los literales de cada avería
  interfaz.pl            menú y preguntas de sí o no por consola
  explicacion.pl         explica por qué se llegó al diagnóstico
  consultas.pl           consultas sobre la base (listar averías, buscar por síntoma)
  pruebas.pl             pruebas automáticas con los casos de la propuesta
```

## Requisitos

- [SWI-Prolog](https://www.swi-prolog.org/) 9 o superior.

## Cómo ejecutarlo

Desde la carpeta del proyecto:

```
swipl src/main.pl
```

Se abre un menú con estas opciones:

1. **Diagnosticar una avería**: se responde a cada pregunta con sí o no (también valen
   `s` y `n`) y al final sale la avería, por qué se llegó a ella y la solución.
2. **Ver las averías que conoce el sistema**, con los síntomas de cada una.
3. **Ver qué averías indica un síntoma** y cuáles descarta.
4. **Ejecutar las pruebas automáticas**: los 10 casos de la propuesta y las métricas.

## Ejemplo de una consulta

```
=== Diagnóstico de averías de PC ===
  1. Diagnosticar una avería
  2. Ver las averías que conoce el sistema
  3. Ver qué averías indica un síntoma
  4. Ejecutar las pruebas automáticas
  0. Salir
Elige una opción:
1
¿El ordenador enciende (se ven luces o se oyen los ventiladores)? (s/n)
s
¿Aparece imagen en el monitor? (s/n)
n
¿Se oyen pitidos al arrancar? (s/n)
s

DIAGNÓSTICO: Fallo de la memoria RAM
He llegado a esta conclusión porque:
  - ¿El ordenador enciende (se ven luces o se oyen los ventiladores)? -> sí
  - ¿Aparece imagen en el monitor? -> no
  - ¿Se oyen pitidos al arrancar? -> sí
Antes descarté:
  * Cable de corriente desconectado, porque
    - ¿El ordenador enciende (se ven luces o se oyen los ventiladores)? -> sí
  * Fallo de la fuente de alimentación, porque
    - ¿El ordenador enciende (se ven luces o se oyen los ventiladores)? -> sí
Solución recomendada: Quita los módulos de RAM, límpialos y vuelve a colocarlos.
```

## Pruebas

```
swipl -l src/main.pl
?- pruebas.     % los 10 casos de la Tabla 1 de la propuesta
?- metricas.    % métricas de la Tabla 2, también sobre las 2048 combinaciones de síntomas
```

Para hacer consultas a mano sin abrir el menú:

```
swipl -l src/main.pl
?- averia(A, L), member(pitidos, L).
?- diagnostico_con([enciende, pitidos], A).   % diagnóstico sin preguntas
```

Resultados (`metricas.`):

| Métrica | Valor | Objetivo |
|---|---|---|
| Exactitud del diagnóstico | 1,00 (10 de 10) | 1,00 |
| Preguntas por consulta | media 4,2; máximo 7 | ≤ 11 |
| Preguntas repetidas | 0 | 0 |
| Completitud de la explicación | 1,00 | 1,00 |

Probando las 2048 combinaciones posibles de los 11 síntomas, ninguna consulta pasa
de 8 preguntas, no se repite ninguna y las 2000 que tienen diagnóstico se explican
completas.

## Cómo añadir una avería

Solo hay que tocar `src/base_conocimiento.pl`, el motor no cambia:

1. Si hace falta un síntoma nuevo, añadir su `pregunta/2`.
2. Añadir `averia/2` con su lista de literales, en el sitio que le toque según la
   prioridad (las de arriba ganan si se cumplen varias).
3. Añadir su `nombre/2` y su `solucion/2`.
4. Añadir un caso en `src/pruebas.pl` y ejecutar `pruebas.`. Antes de los casos se
   revisa la base y avisa si hay un síntoma mal escrito o falta un nombre o una solución.

## Limitaciones

- Las respuestas son solo sí o no; no se puede contestar «no sé».
- Los diagnósticos son categóricos, no hay grados de certeza.
- Se detiene en la primera avería que se cumple, así que no detecta dos averías a la vez.
- Son diez averías comunes; no sustituye a un técnico.

## Estado

Terminado.

## Autor

Manuel Enrique Cardoso Martínez
