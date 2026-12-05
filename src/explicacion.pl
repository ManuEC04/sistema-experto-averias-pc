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
    format('Solución recomendada: ~w~n', [Solucion]).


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
