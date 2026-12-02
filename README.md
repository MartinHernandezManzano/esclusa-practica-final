# La esclusa — UT3.2

Práctica de RA3.a–b (componentes y propiedades) y RA3.g (disparadores). Godot 4.7.

## Cómo probarlo

1. Abrir Godot → Importar → `project.godot`.
2. F5 para ejecutar. Flechas para moverse, R para reiniciar.
3. Para ver las formas: Depuración → Formas de colisión visibles.

## Formas

- **Corta el paso:** la `CollisionShape2D` de `Puerta` (un `StaticBody2D`), igual que los muros.
- **Detecta la entrada:** la `CollisionShape2D` de `Sensor` (un `Area2D`). No bloquea, solo emite `body_entered`.

## Corrección

**Capas y máscara.** Jugador en la capa 2 (Jugador), dron en la capa 3 (Dron). La máscara del `Sensor` tenía marcadas las casillas 1 y 2; la dejo solo con la **2 (Jugador)**, así el sensor detecta al jugador y no al dron. El sensor tampoco ocupa ninguna capa (`collision_layer = 0`). El dron estaba en la capa 0 y lo he puesto en su capa, la 3.

**Condición en `_on_sensor_body_entered`.** Al principio de la función:

```gdscript
if activaciones > 0:
    return
```

Si la puerta ya se abrió, volver a pisar la zona no hace nada y el contador se queda en 1.

### Resultados

| Prueba | Esperado | Resultado |
|---|---|---|
| El jugador pisa el sensor por primera vez (con 3 baterías) | Se abre la puerta. Contador a 1. | _(rellenar al probar)_ |
| El dron cruza antes que el jugador | La puerta sigue cerrada. Contador a 0. | _(rellenar al probar)_ |
| El jugador sale de la zona y vuelve a entrar | La puerta sigue abierta. Contador a 1. | _(rellenar al probar)_ |
| Partida completa hasta la salida | «Entrega completada» | _(rellenar al probar)_ |

## La regla: tres baterías de cinco

He repartido cinco baterías por el mapa (A–E, una de ellas al otro lado de la puerta) y la puerta solo se abre si pisas el sensor con al menos tres; la salida también pide tres. Ahora el jugador tiene que explorar y recoger tres baterías antes de ir al sensor. Se prueba en el sensor azul, antes y después de coger la tercera.

- **Activa la regla:** pisar el sensor con 3 baterías → se abre la puerta, «Activaciones 1».
- **Resultado distinto:** pisar el sensor con 2 baterías → la puerta sigue cerrada, sale «Necesitas 3 baterías para abrir (llevas 2)» y «Activaciones 0». Al coger la tercera, salir y volver a entrar, se abre.
