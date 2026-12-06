:- encoding(utf8).
% =====================================================================
%  pruebas.pl
%  Pruebas automáticas con los casos de la Tabla 1 de la propuesta.
%
%  Uso:   swipl -l src/main.pl      y luego      ?- pruebas.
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


% pruebas: ejecuta todos los casos y dice cuántos dan bien.
pruebas :-
    format('~nCaso  Esperada              Obtenida              Preguntas~n'),
    findall(Ok, (caso(N, Presentes, Esperada),
                 probar_caso(N, Presentes, Esperada, Ok)), Resultados),
    length(Resultados, Total),
    aggregate_all(count, member(si, Resultados), Aciertos),
    Exactitud is Aciertos / Total,
    format('~nAciertos: ~w de ~w (exactitud ~2f)~n', [Aciertos, Total, Exactitud]).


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
