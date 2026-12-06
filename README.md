# Sistema experto para el diagnóstico de averías en PC

Proyecto final de **Programación Declarativa** (MATCOM, Universidad de La Habana).

La idea es hacer en SWI-Prolog un sistema experto basado en reglas que, a partir de
lo que el usuario cuenta del equipo (si enciende, si hay imagen, si suena, etc.),
deduzca cuál es la avería más probable, explique por qué llegó a esa conclusión y
recomiende una solución.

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

(se irán añadiendo el resto de módulos)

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

## Estado

En desarrollo.

## Autor

Manuel Enrique Cardoso Martínez
