:- encoding(utf8).
% =====================================================================
%  motor.pl
%  Motor de inferencia (encadenamiento hacia atrás).
%
%  No sabe nada de computadoras, solo comprueba listas de literales.
%  Necesita cargados base_conocimiento.pl, memoria_trabajo.pl,
%  interfaz.pl (de ahí sale preguntar/2) y explicacion.pl.
% =====================================================================


% diagnosticar: hace una consulta completa, desde cero, y explica el
% resultado (eso ya lo hace explicacion.pl).
diagnosticar :-
    limpiar_memoria,
    (   diagnostico(A)
    ->  explicar(A)
    ;   explicar_sin_diagnostico
    ).


% diagnostico_con(Presentes, A): diagnóstico sin preguntar nada.
% Presentes es la lista de síntomas que hay; los demás se toman como
% ausentes (mundo cerrado). Sirve para las pruebas automáticas.
%
% No se rellena la memoria de antemano: se usa el mismo motor que en
% la consulta normal y las respuestas salen de la lista en vez del
% teclado (ver obtener_respuesta/2). Así se prueba el motor de verdad,
% preguntas perezosas incluidas, y al terminar en la memoria de trabajo
% quedan justo las preguntas que se habrían hecho.
diagnostico_con(Presentes, A) :-
    (   \+ is_list(Presentes)
    ->  writeln('diagnostico_con/2 necesita una lista de síntomas.'),
        fail
    ;   member(S, Presentes), \+ sintoma(S)
    ->  format('Síntoma desconocido: ~w~n', [S]),
        fail
    ;   true
    ),
    limpiar_memoria,
    setup_call_cleanup(
        assertz(caso_simulado(Presentes)),
        once(diagnostico(A0)),
        retractall(caso_simulado(_))),
    A = A0.


% diagnostico(A): A es una avería que explica el caso actual.
% averia/2 va dando las hipótesis en orden. Si falla algún literal,
% el backtracking vuelve aquí y prueba con la siguiente avería.
% diagnosticar solo usa la primera solución (por el ->), que es la de
% más prioridad.
diagnostico(A) :-
    averia(A, Literales),
    todos_se_cumplen(Literales).


% todos_se_cumplen(Literales): se cumplen todos los de la lista.
% Se para en el primero que falle, así no se pregunta de más.
todos_se_cumplen([]).
todos_se_cumplen([L|Resto]) :-
    se_cumple(L),
    todos_se_cumplen(Resto).


% se_cumple(Literal): el literal es cierto para el caso actual.

% 1) no(S): el síntoma NO está. Se usa negación como fallo: es cierto
%    si no se puede demostrar S. El corte es para que no(S) no siga a
%    las otras cláusulas como si fuera un síntoma normal.
se_cumple(no(S)) :- !,
    \+ se_cumple(S).

% 2) Ya se preguntó: se mira la memoria. El corte va ANTES de comparar,
%    si no, cuando la respuesta es no se pasaría a la cláusula 3 y se
%    preguntaría otra vez.
se_cumple(S) :-
    respuesta(S, R), !,
    R == si.

% 3) Todavía no se sabe: se pregunta y se guarda antes de comparar,
%    para que también queden guardados los "no".
se_cumple(S) :-
    obtener_respuesta(S, R),
    guardar_respuesta(S, R),
    R == si.


% obtener_respuesta(S, R): de dónde sale la respuesta de un síntoma.
% Normalmente se le pregunta al usuario, pero si hay un caso simulado
% (lo pone diagnostico_con/2) se contesta solo: sí si el síntoma está
% en la lista y no si no está.
:- dynamic caso_simulado/1.

obtener_respuesta(S, R) :-
    caso_simulado(Presentes), !,
    (   memberchk(S, Presentes)
    ->  R = si
    ;   R = no
    ).
obtener_respuesta(S, R) :-
    preguntar(S, R).
