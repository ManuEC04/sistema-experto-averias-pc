:- encoding(utf8).
% =====================================================================
%  main.pl
%  Programa principal: carga los demás archivos y abre el menú.
%
%    swipl src/main.pl       abre el menú
%    swipl -l src/main.pl    solo carga, para hacer consultas a mano
% =====================================================================

% Las rutas son relativas a este archivo, así que da igual desde qué
% carpeta se ejecute.
:- ensure_loaded(base_conocimiento).
:- ensure_loaded(memoria_trabajo).
:- ensure_loaded(interfaz).
:- ensure_loaded(explicacion).
:- ensure_loaded(motor).
:- ensure_loaded(consultas).
:- ensure_loaded(pruebas).

:- initialization(menu, main).
