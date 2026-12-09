:- encoding(utf8).
% =====================================================================
%  interfaz.pl
%  Interfaz por consola: el menú y las preguntas de sí o no.
% =====================================================================

:- use_module(library(readutil)).     % read_line_to_string/2


% ---------------------------------------------------------------------
%  MENÚ
%  opcion(Tecla, Texto, Meta)
%
%  Las opciones son hechos, igual que las averías. Para poner una nueva
%  basta con añadir una línea aquí.
% ---------------------------------------------------------------------

opcion("1", 'Diagnosticar una avería',                diagnosticar).
opcion("2", 'Ver las averías que conoce el sistema',  listar_averias).
opcion("3", 'Ver qué averías indica un síntoma',      consultar_sintoma).
opcion("4", 'Ejecutar las pruebas automáticas',       evaluacion).
opcion("0", 'Salir',                                  salir).


% menu: enseña las opciones, ejecuta la elegida y vuelve a empezar
% hasta que se elija salir. Cada consulta nueva empieza limpia porque
% diagnosticar ya borra la memoria de trabajo.
menu :-
    mostrar_menu,
    leer_opcion(Meta),
    (   Meta == salir
    ->  writeln('Hasta luego.')
    ;   ejecutar(Meta),
        menu
    ).


% ejecutar(Meta): ejecuta la opción elegida. Si falla o da un error,
% se avisa y el menú sigue, para que el programa no se cierre por eso.
ejecutar(Meta) :-
    catch(ignore(Meta), Error,
          (   print_message(error, Error),
              writeln('Ha habido un error, vuelvo al menú.')
          )).


mostrar_menu :-
    format('~n=== Diagnóstico de averías de PC ===~n'),
    forall(opcion(Tecla, Texto, _),
           format('  ~w. ~w~n', [Tecla, Texto])).


% leer_opcion(Meta): pide una opción hasta que sea una del menú.
leer_opcion(Meta) :-
    writeln('Elige una opción:'),
    leer_linea(Linea),
    (   opcion(Linea, _, Meta0)
    ->  Meta = Meta0
    ;   writeln('Esa opción no existe.'),
        leer_opcion(Meta)
    ).


% ---------------------------------------------------------------------
%  PREGUNTAS DE SÍ O NO
% ---------------------------------------------------------------------

% preguntar(S, R): le hace al usuario la pregunta del síntoma S.
% R siempre sale como si o como no, aunque se haya escrito de otra forma.
preguntar(S, R) :-
    pregunta(S, Texto),
    format('~w (s/n)~n', [Texto]),
    leer_si_no(R).


% leer_si_no(R): si la respuesta no se entiende, la vuelve a pedir.
leer_si_no(R) :-
    leer_linea(Linea),
    (   forma_valida(Linea, R0)
    ->  R = R0
    ;   writeln('No te entiendo, responde sí o no.'),
        leer_si_no(R)
    ).

forma_valida("si", si).
forma_valida("sí", si).
forma_valida("s",  si).
forma_valida("no", no).
forma_valida("n",  no).


% leer_linea(Texto): lee una línea y la devuelve en minúsculas, sin
% espacios ni puntos en los extremos.
% Se lee la línea entera en vez de usar read/1 para que no haga falta
% el punto al final y para que no dé error si se escribe cualquier cosa.
leer_linea(Texto) :-
    read_line_to_string(user_input, Linea),
    (   Linea == end_of_file            % Ctrl+D, ya no hay más que leer
    ->  halt
    ;   string_lower(Linea, Minusculas),
        split_string(Minusculas, "", " \t\r.", [Texto])
    ).
