:- encoding(utf8).
% =====================================================================
%  interfaz.pl
%  Interfaz por consola. Por ahora solo las preguntas de sí o no.
% =====================================================================

:- use_module(library(readutil)).     % read_line_to_string/2


% preguntar(S, R): le hace al usuario la pregunta del síntoma S.
% R siempre sale como si o como no, aunque se haya escrito de otra forma.
preguntar(S, R) :-
    pregunta(S, Texto),
    format('~w (s/n)~n', [Texto]),
    leer_si_no(R).


% leer_si_no(R): lee una línea y, si no se entiende, la vuelve a pedir.
% Se lee la línea entera en vez de usar read/1 para que no haga falta
% el punto al final y para que no dé error si se escribe cualquier cosa.
leer_si_no(R) :-
    read_line_to_string(user_input, Linea),
    (   Linea == end_of_file            % Ctrl+D, ya no hay más que leer
    ->  halt
    ;   interpretar(Linea, R0)
    ->  R = R0
    ;   writeln('No te entiendo, responde sí o no.'),
        leer_si_no(R)
    ).


% interpretar(Linea, R): pasa lo que se escribió a si o no.
% Falla si no es ninguna de las formas válidas. Da igual que haya
% mayúsculas, espacios o un punto al final.
interpretar(Linea, R) :-
    string_lower(Linea, Minusculas),
    split_string(Minusculas, "", " \t\r.", [Limpia]),
    forma_valida(Limpia, R), !.

forma_valida("si", si).
forma_valida("sí", si).
forma_valida("s",  si).
forma_valida("no", no).
forma_valida("n",  no).
