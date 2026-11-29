---
navigation:
  title: Colocar marcas
---

# Colocar marcas

Las **marcas de suelo** van encima de un bloque con la cara superior sólida. La parte de arriba de la marca apunta
hacia donde miras al colocarla: una flecha apunta en dirección contraria a ti. Si se quita el bloque de debajo, la
marca cae como objeto.

Las **marcas de pared** van en el lado de un bloque sólido. Haz clic en el lado de una pared, o en el suelo o el techo
mientras miras una pared: la marca queda mirando hacia ti. Si se quita el bloque de detrás, cae como objeto.

Las marcas no tienen colisión: jugadores, criaturas y objetos las atraviesan. El agua que corre se lleva las marcas de
suelo. Un pistón las empuja, y una marca que se queda sin apoyo cae.

<GameScene zoom="3" interactive={true}>
  <ImportStructure src="scenes/placing.snbt" />
  <IsometricCamera yaw="200" pitch="30" />
</GameScene>
