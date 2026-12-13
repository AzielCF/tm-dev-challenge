# Supuestos y recortes

## Lo que asumí

- R-91. El récord es la mayor cantidad de bajas en una partida de cualquier nivel durante la sesión. Se conserva con R, N y F5. Se reinicia al cerrar el juego porque no se especificó persistencia.

- Pios Battle. Cada nivel dura 60 segundos más el despeje final. Los cangrejos que salen de pantalla se consideran esquivados. El ritmo cambia cada 20 segundos. X mantiene el disparo y R reinicia la partida del nivel actual.
- Un contacto cuesta una vida. El huevo cae al primer apoyo inferior, se rompe y otorga 1,5 segundos de protección al reaparecer. Sin vidas se muestra la derrota. N permite probar cada mapa por separado.

- R-17. Se conserva el impulso y se aumenta la gravedad solo al caer para mantener el alcance vertical sin cambiar mapas.

- R-13. Un archivo Lua exclusivamente declarativo contiene las tres distribuciones. N permite recorrerlas en ciclo desde el inicio de cada mapa para probarlas. Se reutilizan dos ambientes, día y noche.

- R-01. El mundo mide 960 × 540 y se centra con escala uniforme al cambiar la ventana. El panel se mantiene independiente.
- R-01. Las plataformas bloquean por las cuatro caras. Las direcciones opuestas se anulan. Mantener salto repite el salto al aterrizar, como en la base.

## Lo que dejé fuera, y por qué

- R-01. No cambié las utilidades de reloj, conteo y porcentaje porque el movimiento no las utiliza.

## Lo que me dio la IA y no verifiqué

- R-13. Pendiente de validación manual y web.

- R-01. Prueba manual aprobada. Pendiente de ejecución web. En escritorio se probaron las colisiones a 30 y 60 Hz y el dibujo con tres anchos de ventana.
