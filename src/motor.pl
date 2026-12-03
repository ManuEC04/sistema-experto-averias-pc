:- encoding(utf8).
% =====================================================================
%  motor.pl
%  Motor de inferencia (encadenamiento hacia atrás).
%
%  No sabe nada de computadoras, solo comprueba listas de literales.
%  Necesita cargados base_conocimiento.pl, memoria_trabajo.pl e
%  interfaz.pl (de ahí sale preguntar/2).
% =====================================================================


% diagnosticar: hace una consulta completa, desde cero.
% TODO: falta explicar por qué se llegó a esa avería.
diagnosticar :-
    limpiar_memoria,
    (   diagnostico(A)
    ->  nombre(A, Nombre),
        solucion(A, Solucion),
        format('~nDIAGNÓSTICO: ~w~n', [Nombre]),
        format('Solución recomendada: ~w~n', [Solucion])
    ;   format('~nCon esos síntomas no encuentro ninguna avería conocida.~n')
    ).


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
    preguntar(S, R),
    guardar_respuesta(S, R),
    R == si.
