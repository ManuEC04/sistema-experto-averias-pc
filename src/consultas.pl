:- encoding(utf8).
% =====================================================================
%  consultas.pl
%  Consultas sobre la propia base de conocimiento (sin diagnosticar).
%
%  Aquí se ve bien lo de Prolog de usar el mismo hecho en las dos
%  direcciones: averia/2 sirve para diagnosticar y también para
%  preguntar en qué averías aparece un síntoma.
% =====================================================================


% listar_averias: todas las averías con los literales que las definen.
% Salen en el orden de la base, que es también el de prioridad.
listar_averias :-
    format('~nAverías que conoce el sistema (por orden de prioridad):~n'),
    forall(averia(A, Literales),
           (   nombre(A, Nombre),
               literales_a_texto(Literales, Texto),
               format('  - ~w~n      ~w~n', [Nombre, Texto])
           )).


% literales_a_texto(Literales, Texto): pone la lista de
% literales en una línea, con "no" delante de los que van negados.
literales_a_texto(Literales, Texto) :-
    maplist(literal_a_texto, Literales, Partes),
    atomic_list_concat(Partes, ', ', Texto).

literal_a_texto(no(S), T) :- !, atom_concat('no ', S, T).
literal_a_texto(S, S).


% averias_que_indica(S, A): el síntoma S aparece en positivo en A.
averias_que_indica(S, A) :-
    averia(A, Literales),
    memberchk(S, Literales).

% averias_que_descarta(S, A): A necesita que S NO esté, así que si el
% síntoma está, A queda descartada.
averias_que_descarta(S, A) :-
    averia(A, Literales),
    memberchk(no(S), Literales).


% consultar_sintoma: el usuario elige un síntoma y se le dice qué
% averías indica y cuáles descarta.
consultar_sintoma :-
    elegir_sintoma(S),
    pregunta(S, Texto),
    format('~n~w~n', [Texto]),
    findall(N, (averias_que_indica(S, A), nombre(A, N)), Indica),
    findall(N, (averias_que_descarta(S, A), nombre(A, N)), Descarta),
    mostrar_lista('Si la respuesta es sí, puede ser:', Indica),
    mostrar_lista('Y quedan descartadas:', Descarta).


mostrar_lista(Titulo, []) :- !,
    format('~w (ninguna)~n', [Titulo]).
mostrar_lista(Titulo, Lista) :-
    writeln(Titulo),
    forall(member(X, Lista), format('  - ~w~n', [X])).


% elegir_sintoma(S): enseña los síntomas numerados y lee uno.
elegir_sintoma(S) :-
    findall(S0, sintoma(S0), Sintomas),
    format('~nSíntomas:~n'),
    forall(nth1(I, Sintomas, S0),
           format('  ~w. ~w~n', [I, S0])),
    writeln('Elige el número del síntoma:'),
    leer_linea(Linea),
    (   catch(number_string(N, Linea), _, fail),
        integer(N),                     % que no valga 1.5 ni 1e3
        nth1(N, Sintomas, S1)
    ->  S = S1
    ;   writeln('Ese número no está en la lista.'),
        elegir_sintoma(S)
    ).
