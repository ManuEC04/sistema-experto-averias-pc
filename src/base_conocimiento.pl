:- encoding(utf8).
% =====================================================================
%  base_conocimiento.pl
%  Base de conocimiento del sistema experto de averías de PC.
%
%  Aquí solo va el conocimiento del dominio (qué síntomas hay, qué
%  averías y cómo se reconocen). El motor que razona va en otro
%  archivo, así si hay que añadir una avería nueva no se toca el motor.
% =====================================================================


% ---------------------------------------------------------------------
%  SÍNTOMAS
%  pregunta(Sintoma, TextoDeLaPregunta)
%
%  Son los 11 síntomas del conjunto S de la propuesta. Cada uno tiene
%  la pregunta que se le hace al usuario, que responde sí o no.
%  El orden aquí no importa, el orden en que se pregunta lo decide la
%  lista de literales de cada avería.
% ---------------------------------------------------------------------

pregunta(enciende,
         '¿El ordenador enciende (se ven luces o se oyen los ventiladores)?').
pregunta(cable_conectado,
         '¿El cable de corriente está bien conectado al enchufe y a la PC?').
pregunta(imagen,
         '¿Aparece imagen en el monitor?').
pregunta(pitidos,
         '¿Se oyen pitidos al arrancar?').
pregunta(monitor_luz_apagada,
         '¿La luz de encendido del monitor está apagada?').
pregunta(mensaje_sin_disco,
         '¿Sale un mensaje del tipo "No boot device" o "Disco no encontrado"?').
pregunta(pantalla_azul,
         '¿Aparece una pantalla azul con un mensaje de error?').
pregunta(se_apaga_solo,
         '¿El ordenador se apaga solo después de un rato?').
pregunta(ventiladores_ruidosos,
         '¿Los ventiladores hacen mucho ruido o la carcasa está muy caliente?').
pregunta(lento,
         '¿El ordenador va mucho más lento de lo normal?').
pregunta(ventanas_emergentes,
         '¿Aparecen ventanas emergentes o programas que no instalaste?').


% sintoma(S): S es un síntoma conocido por el sistema.
% Lo saco de pregunta/2 para no tener la lista repetida en dos sitios.
sintoma(S) :- pregunta(S, _).


% ---------------------------------------------------------------------
%  AVERÍAS
%  averia(Id, ListaDeLiterales)
%
%  Una avería se diagnostica cuando se cumplen TODOS sus literales.
%  Un literal es un síntoma s (tiene que estar) o no(s) (no tiene que
%  estar).
%
%  Ojo con el orden:
%   - el de las cláusulas es la prioridad: si se cumplen dos averías
%     gana la que esté primero.
%   - el de cada lista es el orden en que se hacen las preguntas, por
%     eso van primero los síntomas más generales (enciende, imagen).
% ---------------------------------------------------------------------

% no enciende
averia(cable_desconectado,   [no(enciende), no(cable_conectado)]).
averia(fuente_alimentacion,  [no(enciende), cable_conectado]).

% enciende pero no da imagen
averia(memoria_ram,          [enciende, no(imagen), pitidos]).
averia(monitor,              [enciende, no(imagen), no(pitidos),
                              monitor_luz_apagada]).
averia(tarjeta_grafica,      [enciende, no(imagen), no(pitidos),
                              no(monitor_luz_apagada)]).

% enciende y da imagen, pero algo va mal
averia(disco_duro,           [enciende, imagen, mensaje_sin_disco]).
averia(sistema_operativo,    [enciende, imagen, pantalla_azul]).
averia(sobrecalentamiento,   [enciende, imagen, se_apaga_solo,
                              ventiladores_ruidosos]).
averia(malware,              [enciende, imagen, lento,
                              ventanas_emergentes]).
averia(poca_memoria,         [enciende, imagen, lento,
                              no(ventanas_emergentes)]).


% nombre(Averia, Texto): nombre que se le enseña al usuario.
nombre(cable_desconectado,   'Cable de corriente desconectado').
nombre(fuente_alimentacion,  'Fallo de la fuente de alimentación').
nombre(memoria_ram,          'Fallo de la memoria RAM').
nombre(monitor,              'Monitor apagado o averiado').
nombre(tarjeta_grafica,      'Fallo de la tarjeta gráfica').
nombre(disco_duro,           'Fallo del disco duro').
nombre(sistema_operativo,    'Sistema operativo dañado').
nombre(sobrecalentamiento,   'Sobrecalentamiento').
nombre(malware,              'Infección por malware').
nombre(poca_memoria,         'Memoria RAM insuficiente').
