:- encoding(utf8).
% =====================================================================
%  motor.pl
%  Motor de inferencia (encadenamiento hacia atrás).
%
%  No sabe nada de computadoras, solo comprueba listas de literales.
%  Necesita cargados base_conocimiento.pl y memoria_trabajo.pl.
% =====================================================================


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


% preguntar(S, R): le hace al usuario la pregunta del síntoma S.
% TODO: por ahora lee con read/1 (hay que escribir si. o no. con el
% punto) y no comprueba que la respuesta sea válida.
preguntar(S, R) :-
    pregunta(S, Texto),
    format('~w (si./no.) ', [Texto]),
    read(R).
