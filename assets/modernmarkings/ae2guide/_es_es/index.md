---
navigation:
  title: Modern Markings
---

# Modern Markings

Marcas planas para suelos y paredes: líneas de carretera y de fábrica, flechas, franjas de peligro, señales de
advertencia, letras, números y señales de voltaje. Hay 87 marcas de suelo y 83 marcas de pared. Son capas
finas sin colisión: se pasa por encima y a través de ellas, y se rompen al instante.

<GameScene zoom="2" interactive={true}>
  <ImportStructure src="scenes/showcase.snbt" />
  <IsometricCamera yaw="200" pitch="45" />
</GameScene>

## Conseguir marcas

Un papel sobre un tablón de roble da 64 marcas de suelo de salida; el papel al lado del tablón da 64 marcas de pared
de salida.

<RecipeFor id="floor_marking_exit" />

<RecipeFor id="wall_marking_exit" />

En un **cortapiedras**, cualquier marca de suelo se convierte en cualquier otra marca de suelo, y cualquier marca de
pared en cualquier otra marca de pared, una por una.

<Recipe id="modernmarkings:stonecutting/floor_marking_yellow_arrow" />

Además, cada marca arde 4 ticks en un horno.

## Páginas

<SubPages />
