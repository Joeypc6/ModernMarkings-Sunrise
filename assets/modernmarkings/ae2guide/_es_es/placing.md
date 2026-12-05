---
navigation:
  title: Colocar marcas
---

# Colocar marcas

Las **marcas de suelo** van encima de un bloque con la cara superior sólida. La parte de arriba de la marca apunta
hacia donde miras al colocarla: una flecha apunta en dirección contraria a ti. Si se quita el bloque de debajo, la
marca cae como objeto.

Las **marcas de pared** van en el lado de un bloque sólido. Mira una pared y haz clic en ella: la marca queda mirando
hacia ti. Si haces clic en el suelo o el techo, queda en el borde más cercano a ti, como en el original, y cae con el
siguiente cambio si detrás no hay bloque. Si se quita el bloque de detrás, cae como objeto.

Las marcas no tienen colisión: jugadores, criaturas y objetos las atraviesan. El agua y la lava se llevan las
marcas. El vidrio, el hielo y las hojas no las sostienen. Un pistón las empuja, y una marca que se queda sin apoyo cae.

<GameScene zoom="3" interactive={true}>
  <ImportStructure src="scenes/placing.snbt" />
  <IsometricCamera yaw="200" pitch="30" />
</GameScene>
