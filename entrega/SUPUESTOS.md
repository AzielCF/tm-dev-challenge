# Supuestos y recortes

## Lo que asumí

- Los granos dorados conceden un escudo de un impacto, sin acumulación. Los enemigos entran por la derecha en dos alturas y cada quinto cangrejo resiste tres impactos. El jefe aparece por la derecha y puede cambiar de dirección dentro de la arena.

- R-70. P inicia dos recorridos simultáneos independientes con el mismo teclado, sin colisiones entre jugadores. J1 usa A/D, espacio y X. J2 usa flechas y M. TAB pausa ambos.

- Al reabrir LÖVE para cargar main.lua, el panel volvió a registrar los requisitos previos con el minuto de reanudación. Para el orden original usé los minutos de la consulta de estado del servidor. No modifiqué el archivo generado.

- R-24. La superficie dorada se desplaza horizontalmente. Solo transporta a quien esté apoyado. El desplazamiento se limita contra paredes y la plataforma se detiene al alcanzar al jugador de lado.

- R-94. TAB pausa y reanuda la simulación. F1 alterna el panel. La evaluación y su reloj siguen activos.

- El maíz cambia automáticamente a explosivo, perseguidor y metralleta a las 3, 6 y 10 bajas del nivel. El daño reinicia el crecimiento visual, no el arma. La colisión del pollito se mantiene estable. Cada nivel empieza con tres vidas y maíz normal.
- R-82 sustituye la selección de R-13. Un único nivel de 8640 px reúne los tres diseños en tramos de día, noche y día. Al alcanzar la bandera se cierra la arena. El jefe requiere alcanzar la bandera y sobrevivir 60 segundos. El reloj se pausa durante la reaparición.

- R-91. El récord es la mayor cantidad de bajas en una partida de cualquier nivel durante la sesión. Se conserva con R y F5. Se reinicia al cerrar el juego porque no se especificó persistencia.

- Pios Battle. Cada nivel dura 60 segundos más el despeje final. Los cangrejos que salen de pantalla se consideran esquivados. El ritmo cambia cada 20 segundos. X mantiene el disparo y R reinicia la partida del nivel actual.
- Un contacto cuesta una vida. El huevo cae al primer apoyo inferior, se rompe y otorga 1,5 segundos de protección al reaparecer. Sin vidas se muestra la derrota.

- R-17. Se conserva el impulso y se aumenta la gravedad solo al caer para mantener el alcance vertical sin cambiar mapas.

- R-13. Un archivo Lua exclusivamente declarativo contiene las tres distribuciones. Se reutilizan dos ambientes, día y noche.

- R-01. La vista mide 960 × 540 y se centra con escala uniforme al cambiar la ventana. El panel se mantiene independiente.
- R-01. Las plataformas bloquean por las cuatro caras. Las direcciones opuestas se anulan. Mantener salto repite el salto al aterrizar, como en la base.

## Lo que dejé fuera, y por qué

- R-01. No cambié las utilidades de reloj, conteo y porcentaje porque el movimiento no las utiliza.

## Lo que me dio la IA y no verifiqué

- Pendiente de prueba manual de la progresión y del equilibrio de dificultad. En simulación a 30 y 60 Hz se completa el recorrido con saltos, disparos y cambios de dirección en unos 67 segundos.

- R-13. Pendiente de validación manual y web.

- R-01. Prueba manual aprobada. Pendiente de ejecución web. En escritorio se probaron las colisiones a 30 y 60 Hz y el dibujo con tres anchos de ventana.
