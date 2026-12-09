:- encoding(utf8).
% =====================================================================
%  pruebas.pl
%  Pruebas automáticas con los casos de la Tabla 1 de la propuesta.
%
%  Uso:   swipl -l src/main.pl      y luego      ?- pruebas.
%                                            o   ?- metricas.
%  (también está en la opción 4 del menú, que hace las dos cosas)
% =====================================================================


% caso(N, SintomasPresentes, AveriaEsperada)
% Un caso por avería. Los síntomas que no están en la lista se toman
% como ausentes.
caso(1,  [],                                     cable_desconectado).
caso(2,  [cable_conectado],                      fuente_alimentacion).
caso(3,  [enciende, pitidos],                    memoria_ram).
caso(4,  [enciende, monitor_luz_apagada],        monitor).
caso(5,  [enciende],                             tarjeta_grafica).
caso(6,  [enciende, imagen, mensaje_sin_disco],  disco_duro).
caso(7,  [enciende, imagen, pantalla_azul],      sistema_operativo).
caso(8,  [enciende, imagen, se_apaga_solo, ventiladores_ruidosos],
                                                 sobrecalentamiento).
caso(9,  [enciende, imagen, lento, ventanas_emergentes],
                                                 malware).
caso(10, [enciende, imagen, lento],              poca_memoria).


% pruebas: comprueba la base y ejecuta todos los casos.
pruebas :-
    comprobar_base,
    format('~nCaso  Esperada              Obtenida              Preguntas~n'),
    findall(Ok, (caso(N, Presentes, Esperada),
                 probar_caso(N, Presentes, Esperada, Ok)), Resultados),
    length(Resultados, Total),
    aggregate_all(count, member(si, Resultados), Aciertos),
    Exactitud is Aciertos / Total,
    format('~nAciertos: ~w de ~w (exactitud ~2f)~n', [Aciertos, Total, Exactitud]).


% comprobar_base: revisa que la base de conocimiento esté bien escrita.
% Sirve sobre todo al añadir averías nuevas: un síntoma mal escrito en
% una lista no daría error, simplemente esa avería nunca saldría.
comprobar_base :-
    findall(E, error_base(E), Errores),
    (   Errores == []
    ->  writeln('Base de conocimiento: sin errores.')
    ;   writeln('Errores en la base de conocimiento:'),
        forall(member(E, Errores), format('  - ~w~n', [E]))
    ).

% error_base(E): E describe un problema de la base.
error_base(sintoma_desconocido(A, S)) :-
    averia(A, Literales),
    member(L, Literales),
    sintoma_del_literal(L, S),
    \+ sintoma(S).
error_base(sin_nombre(A)) :-
    averia(A, _), \+ nombre(A, _).
error_base(sin_solucion(A)) :-
    averia(A, _), \+ solucion(A, _).
error_base(averia_repetida(A)) :-
    averia(A, _),
    aggregate_all(count, averia(A, _), N), N > 1.
error_base(sintoma_sin_usar(S)) :-
    sintoma(S),
    \+ ( averia(_, Literales),
         member(L, Literales),
         sintoma_del_literal(L, S) ).


% probar_caso(N, Presentes, Esperada, Ok): ejecuta un caso, imprime su
% fila y deja Ok = si si salió la avería esperada.
probar_caso(N, Presentes, Esperada, Ok) :-
    (   diagnostico_con(Presentes, Obtenida)
    ->  true
    ;   Obtenida = ninguna
    ),
    numero_preguntas(Preguntas),
    (   Obtenida == Esperada
    ->  Ok = si, Marca = ''
    ;   Ok = no, Marca = '  <-- FALLO'
    ),
    format('~w~t~6|~w~t~28|~w~t~50|~w~w~n',
           [N, Esperada, Obtenida, Preguntas, Marca]).


% numero_preguntas(N): cuántas preguntas se hicieron en la última
% consulta, o sea cuántas respuestas hay en la memoria de trabajo.
numero_preguntas(N) :-
    aggregate_all(count, respuesta(_, _), N).


% ---------------------------------------------------------------------
%  MÉTRICAS (Tabla 2 de la propuesta)
% ---------------------------------------------------------------------

% evaluacion: lo que ejecuta la opción del menú.
evaluacion :-
    pruebas,
    metricas.


% metricas: calcula las métricas sobre los casos de la tabla y además
% sobre TODAS las combinaciones posibles de síntomas (2^11 = 2048),
% para comprobar la cota de preguntas de la Proposición 5.1.
metricas :-
    % casos de la tabla
    findall(m(Ok, N, Rep, Comp),
            (caso(_, Presentes, Esperada),
             medir(Presentes, Obtenida, N, Rep, Comp),
             (Obtenida == Esperada -> Ok = 1 ; Ok = 0)),
            Casos),
    length(Casos, Total),
    sumar(Casos, 1, Aciertos),
    sumar(Casos, 2, Preguntas),
    maximo(Casos, 2, MaxPreguntas),
    sumar(Casos, 3, Repetidas),
    sumar(Casos, 4, Completas),
    Exactitud is Aciertos / Total,
    Media is Preguntas / Total,
    Completitud is Completas / Total,
    aggregate_all(count, sintoma(_), NumSintomas),
    format('~nMétrica~t~34|Valor~t~44|Objetivo~n'),
    format('Exactitud del diagnóstico~t~34|~2f~t~44|1.00~n', [Exactitud]),
    format('Preguntas por consulta (media)~t~34|~2f~t~44|<= ~w~n', [Media, NumSintomas]),
    format('Preguntas por consulta (máximo)~t~34|~w~t~44|<= ~w~n', [MaxPreguntas, NumSintomas]),
    format('Preguntas repetidas~t~34|~w~t~44|0~n', [Repetidas]),
    format('Completitud de la explicación~t~34|~2f~t~44|1.00~n', [Completitud]),

    % todas las combinaciones
    findall(S, sintoma(S), Sintomas),
    findall(m(Diag, N2, Rep2, Comp2),
            (subconjunto(Sintomas, Presentes2),
             medir(Presentes2, Obtenida2, N2, Rep2, Comp2),
             (Obtenida2 == ninguna -> Diag = 0 ; Diag = 1)),
            Todas),
    length(Todas, TotalComb),
    sumar(Todas, 1, ConDiagnostico),
    maximo(Todas, 2, MaxComb),
    sumar(Todas, 3, RepComb),
    sumar(Todas, 4, CompComb),
    format('~nCon las ~w combinaciones posibles de síntomas:~n', [TotalComb]),
    format('  máximo de preguntas en una consulta: ~w (la cota es ~w)~n', [MaxComb, NumSintomas]),
    format('  preguntas repetidas: ~w~n', [RepComb]),
    format('  combinaciones con diagnóstico: ~w~n', [ConDiagnostico]),
    format('  explicaciones completas: ~w de ~w~n', [CompComb, ConDiagnostico]).


% medir(Presentes, Obtenida, N, Repetidas, Completa): hace el
% diagnóstico sin preguntas y mide:
%   N         preguntas que se habrían hecho
%   Repetidas síntomas guardados más de una vez en la memoria
%   Completa  1 si la explicación tiene todos sus literales y la
%             solución (0 si no, o si no hubo diagnóstico)
medir(Presentes, Obtenida, N, Repetidas, Completa) :-
    (   diagnostico_con(Presentes, A)
    ->  Obtenida = A
    ;   Obtenida = ninguna
    ),
    numero_preguntas(N),
    findall(S, respuesta(S, _), Guardados),
    sort(Guardados, Distintos),
    length(Distintos, ND),
    Repetidas is N - ND,
    (   Obtenida \== ninguna,
        explicacion_completa(Obtenida)
    ->  Completa = 1
    ;   Completa = 0
    ).


% explicacion_completa(A): cada literal de A tiene su respuesta en la
% memoria, A tiene solución y explicar/1 termina bien (la salida se
% tira, aquí solo interesa que no falle).
explicacion_completa(A) :-
    averia(A, Literales),
    forall(member(L, Literales),
           (sintoma_del_literal(L, S), respuesta(S, _))),
    solucion(A, _),
    with_output_to(string(_), explicar(A)).


% subconjunto(Lista, Sub): Sub es un subconjunto de Lista. Por
% backtracking va dando los 2^n subconjuntos.
subconjunto([], []).
subconjunto([X|Xs], [X|Ys]) :- subconjunto(Xs, Ys).
subconjunto([_|Xs], Ys)     :- subconjunto(Xs, Ys).


% sumar(Lista, I, Suma) y maximo(Lista, I, Max): suma o máximo del
% argumento I de los términos m(...) de la lista.
sumar(Lista, I, Suma) :-
    aggregate_all(sum(X), (member(M, Lista), arg(I, M, X)), Suma).

maximo(Lista, I, Max) :-
    aggregate_all(max(X), (member(M, Lista), arg(I, M, X)), Max).
