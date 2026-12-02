:- encoding(utf8).
% =====================================================================
%  memoria_trabajo.pl
%  Memoria de trabajo: lo que se sabe del caso que se está consultando.
%
%  Es el conjunto R de la propuesta, o sea los pares (síntoma, sí/no)
%  que ha ido contestando el usuario.
% =====================================================================

% respuesta(Sintoma, R), con R = si o R = no.
% Tiene que ser dinámica porque se llena mientras corre el programa.
% Además, así consultarla vacía simplemente falla y no da error.
:- dynamic respuesta/2.


% guardar_respuesta(S, R): apunta lo que contestó el usuario.
% assertz no se deshace con el backtracking, y eso es justo lo que hace
% falta: si se descarta una avería, sus respuestas siguen valiendo para
% las siguientes.
guardar_respuesta(S, R) :-
    assertz(respuesta(S, R)).


% limpiar_memoria: borra todo para empezar una consulta nueva.
limpiar_memoria :-
    retractall(respuesta(_, _)).
