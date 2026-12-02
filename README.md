# La esclusa — UT3.2

Práctica de RA3.a–b (componentes y propiedades) y RA3.g (disparadores). Godot 4.7.

## Cómo probarlo

1. Abrir Godot → Importar → `project.godot`.
2. F5 para ejecutar. Flechas para moverse, R para reiniciar.
3. Para ver las formas: Depuración → Formas de colisión visibles.

## Formas

- **Corta el paso:** la `CollisionShape2D` de `Puerta` (un `StaticBody2D`), igual que los muros.
- **Detecta la entrada:** la `CollisionShape2D` de `Sensor` (un `Area2D`). No bloquea, solo emite `body_entered` y `body_exited`.

## Corrección de la práctica

Capas: Jugador en la capa 2 y dron en la capa 3 (estaba en la 0 y no lo detectaba nada).

1. **Máscara del Sensor:** tenía las casillas 1 y 2. Para la corrección la dejé solo en la **2 (Jugador)**: el sensor detecta al jugador y el dron pasa sin abrir.
2. **Condición en `_on_sensor_body_entered`:** `if activaciones > 0: return` al principio, para que al volver a pisar la zona el contador siga en 1.

| Prueba | Esperado | Resultado |
|---|---|---|
| El jugador pisa el sensor por primera vez | Se abre la puerta. Contador a 1. | _(rellenar)_ |
| El dron cruza antes que el jugador | La puerta sigue cerrada. Contador a 0. | _(rellenar)_ |
| El jugador sale de la zona y vuelve a entrar | La puerta sigue abierta. Contador a 1. | _(rellenar)_ |

Estas pruebas corresponden a la versión de la corrección. Mi regla (abajo) cambia este comportamiento a propósito.

## Mi regla: esclusa con presencia, tres baterías y puerta que aplasta

Hay cinco baterías por el mapa y hacen falta tres. La puerta ya no se queda abierta: solo está abierta mientras haya alguien encima del sensor (el jugador **o el dron**, la máscara ahora tiene las casillas 2 y 3) y en cuanto se vacía se cierra. Como el sensor no llega hasta la puerta, el jugador tiene que cruzar justo cuando el dron pasa por el sensor; si la puerta se cierra con él debajo, lo aplasta y la partida acaba en un charco rojo. Se prueba en el sensor azul y la puerta naranja.

- `cuerpos_encima` cuenta quién hay en el sensor (`body_entered` suma, `body_exited` resta).
- `_actualizar_puerta()` abre si `cuerpos_encima > 0` y baterías ≥ 3, y cierra si el sensor se vacía. `Activaciones` cuenta cada apertura.
- `_aplastar_jugador()` esconde y para al jugador, y crea el charco y las gotas con `Polygon2D` y `Tween`.

**Casos:**

- **Activa la regla:** con 3 baterías, quedarse en la puerta mientras el dron sale del sensor → la puerta se cierra encima, charco rojo y «¡La puerta te ha aplastado!».
- **Resultado distinto:** con 3 baterías, cruzar la puerta mientras el dron sigue en el sensor → se pasa al otro lado y se puede llegar a la salida («Entrega completada»).
- Extra: con 2 baterías la puerta no se abre aunque el dron esté encima («Necesitas 3 baterías»).

## Prueba con un compañero

mi compañer me puso gesto de aprobación al ver como el jugador estallaba en sangre
