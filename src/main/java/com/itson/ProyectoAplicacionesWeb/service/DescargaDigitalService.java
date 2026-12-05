package com.itson.ProyectoAplicacionesWeb.service;

import com.itson.ProyectoAplicacionesWeb.dto.OrdenCompraResponseDTO;
import com.itson.ProyectoAplicacionesWeb.storage.AlmacenamientoArchivos;

import org.springframework.core.io.ClassPathResource;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.io.InputStream;

/**
 * Gestiona la descarga de libros digitales.
 *
 * Reutiliza la validación de propiedad de las órdenes.
 * No modifica inventarios ni entidades JPA. El archivo se obtiene
 * del proveedor de almacenamiento configurado (local o Cloudinary).
 */
@Service
public class DescargaDigitalService {

    /** Clave lógica del PDF de demostración. */
    public static final String CLAVE_PDF_DEMO =
            "descargas/raudskinna-muestra-digital.pdf";

    private final OrdenCompraService ordenCompraService;
    private final AlmacenamientoArchivos almacenamiento;

    public DescargaDigitalService(
            OrdenCompraService ordenCompraService,
            AlmacenamientoArchivos almacenamiento) {

        this.ordenCompraService = ordenCompraService;
        this.almacenamiento = almacenamiento;
    }

    /**
     * Autoriza la descarga de un libro digital adquirido.
     *
     * Requisitos:
     * - La orden pertenece al cliente autenticado.
     * - El formato solicitado está incluido en la orden.
     * - El artículo adquirido es digital.
     * - La orden no está cancelada.
     *
     * El PDF se habilita desde que se confirma la compra, aunque
     * la orden también incluya libros físicos que aún no se entregan.
     */
    public byte[] descargar(
            String correo,
            Long ordenId,
            Long formatoId) {

        if (formatoId == null || formatoId <= 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "El formato solicitado no es válido."
            );
        }

        // También valida la identidad y propiedad de la orden.
        OrdenCompraResponseDTO orden =
                ordenCompraService.consultarOrdenPropia(
                        correo, ordenId
                );

        boolean formatoAdquirido = orden.detalles().stream()
                .anyMatch(detalle ->
                        formatoId.equals(detalle.formatoLibroId())
                                && "DIGITAL".equals(detalle.formato())
                );

        if (!formatoAdquirido) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "No existe una compra digital asociada."
            );
        }

        // El contenido digital está disponible desde que existe la
        // compra; solo se retira si la orden fue cancelada.
        boolean descargaAutorizada =
                !"CANCELADO".equals(orden.estado());

        if (!descargaAutorizada) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "La orden está cancelada y ya no permite descargas."
            );
        }

        return leerPdfDemo();
    }

    /**
     * Recupera el PDF de demostración desde el proveedor activo.
     *
     * El archivo también viaja dentro del JAR. Si el proveedor no
     * lo tiene cargado (por ejemplo, Cloudinary sin el asset) o no
     * responde, se usa esa copia empaquetada para que la descarga
     * de demostración no dependa de la red.
     */
    private byte[] leerPdfDemo() {
        byte[] archivo = null;

        try {
            archivo = almacenamiento.leer(CLAVE_PDF_DEMO).orElse(null);
        } catch (RuntimeException e) {
            // Se intenta el recurso empaquetado antes de fallar.
        }

        return archivo != null ? archivo : leerPdfEmpaquetado();
    }

    /** Lee la copia del PDF de demostración incluida en el JAR. */
    private byte[] leerPdfEmpaquetado() {
        ClassPathResource recurso = new ClassPathResource(CLAVE_PDF_DEMO);

        if (!recurso.exists()) {
            throw new ResponseStatusException(
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    "No se pudo recuperar el archivo digital."
            );
        }

        try (InputStream entrada = recurso.getInputStream()) {
            return entrada.readAllBytes();
        } catch (IOException e) {
            throw new ResponseStatusException(
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    "No se pudo recuperar el archivo digital.",
                    e
            );
        }
    }
}
