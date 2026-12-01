<h1 align="center">🎨 Informática Gráfica · UGR</h1>

<p align="center">
  Prácticas de Informática Gráfica del Doble Grado en Informática y Matemáticas (Universidad de Granada).<br>
  Gráficos 3D construidos desde cero con <b>Godot 4</b> y <b>GDScript</b>: mallas, revolución, modelos jerárquicos, iluminación, texturas e interacción.
</p>

---

## 🗂️ Prácticas

| | Práctica | Qué se hace |
|:-:|---|---|
| 🔺 | [**P1** · Mallas básicas](./P1) | Polígono regular, pirámide, estrella en Z y vista de aristas, con cámara orbital |
| 🌀 | [**P2** · Superficies de revolución](./P2) | Cilindro, esfera, cono, donut y torre generados girando un perfil 2D, además de casa, rejilla y cubos de 8 y 24 vértices |
| 🏗️ | [**P3** · Modelo jerárquico](./P3) | Objeto articulado con base, brazos y cable organizado como grafo de escena |
| 💡 | [**P4** · Luces y texturas](./P4) | Iluminación (direccional, omnidireccional y foco), texturas y mapas de normales |
| 🖱️ | [**P5** · Interacción](./P5) | Selección y manipulación de las piezas del modelo jerárquico con ratón y teclado |

---

## 🌀 P2 · Superficies de revolución

Cada objeto sale de un **perfil 2D** (una lista de puntos en el plano X-Y) que se gira alrededor del eje Y para generar la malla 3D.

<p align="center">
  <img src="assets/p2_revolucion.png" alt="Cilindro, esfera, torre y cono generados por revolución" width="100%">
</p>

---

## 🏗️ P3 · Modelo jerárquico

Un objeto articulado donde el movimiento de cada pieza arrastra a las que dependen de ella: la base mueve el brazo principal, este el secundario y este el cable.

<p align="center">
  <img src="assets/p3_grua.png" alt="Modelo jerárquico articulado" width="80%">
</p>

---

## 💡 P4 · Luces y texturas

Escena con distintos tipos de luz, materiales y texturas, incluido un **mapa de normales** en las paredes y el logo de la UGR en un cubo.

<p align="center">
  <img src="assets/p4_texturas_luces.png" alt="Donuts con materiales y paredes con mapa de normales" width="85%">
</p>

---

## 🚀 Cómo abrirlo

1. Instala [Godot 4](https://godotengine.org/download).
2. Abre Godot, pulsa **Importar** y elige el archivo `project.godot` de la práctica que quieras.
3. Ejecuta la escena con `F5`. Con el ratón se mueve la cámara orbital.

---
