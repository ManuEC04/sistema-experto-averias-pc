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


% ---------------------------------------------------------------------
%  SOLUCIONES
%  solucion(Averia, Texto)
%
%  Es la función ρ de la propuesta: a cada avería le toca una sola
%  solución. Son primeras cosas que puede probar el usuario, no
%  sustituyen a un técnico.
% ---------------------------------------------------------------------

solucion(cable_desconectado,
         'Conecta bien el cable a la PC y al enchufe, y prueba con otro enchufe.').
solucion(fuente_alimentacion,
         'Prueba con otro cable y, si sigue igual, cambia la fuente. No la abras, puede dar corriente aunque esté desconectada.').
solucion(memoria_ram,
         'Quita los módulos de RAM, límpialos y vuelve a colocarlos.').
solucion(monitor,
         'Revisa el cable de corriente y el botón de encendido del monitor. Si no prende, prueba con otro monitor.').
solucion(tarjeta_grafica,
         'Revisa el cable de video y vuelve a colocar la tarjeta gráfica. Si la placa tiene video integrado, prueba con esa salida.').
solucion(disco_duro,
         'Revisa los cables del disco y el orden de arranque en la BIOS. Si no lo detecta, hay que cambiar el disco.').
solucion(sistema_operativo,
         'Apunta el código del error, arranca en modo seguro y repara el sistema. Si no se arregla, guarda tus datos y reinstálalo.').
solucion(sobrecalentamiento,
         'Apaga la PC, limpia el polvo de los ventiladores y cambia la pasta térmica del procesador.').
solucion(malware,
         'Desconecta la PC de internet, pasa un antivirus actualizado y desinstala los programas que no conozcas.').
solucion(poca_memoria,
         'Cierra los programas que no uses, quita los que arrancan con el sistema y, si puedes, amplía la RAM.').
