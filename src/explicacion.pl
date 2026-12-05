:- encoding(utf8).
% =====================================================================
%  explicacion.pl
%  Módulo de explicación: cuenta por qué se llegó al diagnóstico.
%
%  No vuelve a razonar nada. Todo lo saca de la lista de literales de
%  la avería y de lo que quedó guardado en la memoria de trabajo.
% =====================================================================


% explicar(A): muestra el diagnóstico A, los literales que lo
% justifican con la respuesta que dio el usuario, y la solución.
explicar(A) :-
    nombre(A, Nombre),
    averia(A, Literales),
    solucion(A, Solucion),
    format('~nDIAGNÓSTICO: ~w~n', [Nombre]),
    writeln('He llegado a esta conclusión porque:'),
    forall(member(L, Literales), mostrar_literal(L)),
    mostrar_descartadas(A),
    format('Solución recomendada: ~w~n', [Solucion]).


% explicar_sin_diagnostico: cuando ninguna avería encaja, por lo menos
% se dice por qué se descartó cada una.
explicar_sin_diagnostico :-
    format('~nCon esos síntomas no encuentro ninguna avería conocida.~n'),
    mostrar_descartadas(ninguna).


% mostrar_descartadas(A): las averías que se probaron antes que A y
% el literal por el que se cayó cada una. Es lo que hizo el
% backtracking: probar una hipótesis, ver que falla y pasar a otra.
% Con A = ninguna salen todas, porque se probaron todas.
mostrar_descartadas(A) :-
    findall(B-L, (averia_anterior(A, B), primer_literal_falso(B, L)), Lista),
    (   Lista == []
    ->  true
    ;   writeln('Antes descarté:'),
        forall(member(B-L, Lista),
               (   nombre(B, Nombre),
                   format('  * ~w, porque~n  ', [Nombre]),
                   mostrar_literal(L)
               ))
    ).


% averia_anterior(A, B): B está antes que A en la base de conocimiento.
% Como averia/2 las devuelve en orden, basta con parar al llegar a A.
averia_anterior(A, B) :-
    averia(B, _),
    (   B == A
    ->  !, fail
    ;   true
    ).


% primer_literal_falso(B, L): el primer literal de B que no se cumple
% según la memoria de trabajo. Aquí no se pregunta nada: si el motor
% descartó B, ese literal ya tiene respuesta guardada.
primer_literal_falso(B, L) :-
    averia(B, Literales),
    member(L, Literales),
    \+ cumple_segun_memoria(L), !.

cumple_segun_memoria(no(S)) :- !, respuesta(S, no).
cumple_segun_memoria(S)     :- respuesta(S, si).


% mostrar_literal(L): una línea con la pregunta y lo que se contestó.
% Para no(S) también se enseña la pregunta de S, con su "no".
mostrar_literal(L) :-
    sintoma_del_literal(L, S),
    pregunta(S, Texto),
    respuesta(S, R),
    texto_respuesta(R, TextoR),
    format('  - ~w -> ~w~n', [Texto, TextoR]).


% sintoma_del_literal(L, S): el síntoma que hay dentro del literal.
sintoma_del_literal(no(S), S) :- !.
sintoma_del_literal(S, S).

texto_respuesta(si, 'sí').
texto_respuesta(no, 'no').
