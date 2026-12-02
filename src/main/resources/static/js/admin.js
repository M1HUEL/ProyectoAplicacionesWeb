/**
 * Confirmaciones del panel administrativo.
 *
 * Cualquier formulario con el atributo data-confirmar
 * pide confirmación antes de enviarse. Se usa para
 * acciones destructivas o cambios de estado sensibles.
 */
document.addEventListener("submit", function (event) {
  const formulario = event.target;
  const mensaje = formulario.getAttribute("data-confirmar");

  if (mensaje && !window.confirm(mensaje)) {
    event.preventDefault();
  }
});
