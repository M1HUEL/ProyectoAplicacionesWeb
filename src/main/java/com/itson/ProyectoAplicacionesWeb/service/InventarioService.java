package com.itson.ProyectoAplicacionesWeb.service;

import com.itson.ProyectoAplicacionesWeb.dto.AjusteInventarioDTO;
import com.itson.ProyectoAplicacionesWeb.exception.InventarioInsuficienteException;
import com.itson.ProyectoAplicacionesWeb.model.FormatoLibro;
import com.itson.ProyectoAplicacionesWeb.model.Formato;
import com.itson.ProyectoAplicacionesWeb.model.ItemStock;
import com.itson.ProyectoAplicacionesWeb.model.MotivoAjuste;
import com.itson.ProyectoAplicacionesWeb.model.MovimientoInventario;
import com.itson.ProyectoAplicacionesWeb.repository.FormatoLibroRepository;
import com.itson.ProyectoAplicacionesWeb.repository.ItemStockRepository;
import com.itson.ProyectoAplicacionesWeb.repository.MovimientoInventarioRepository;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;


@Service
public class InventarioService {
    /** Máximo de unidades que puede mover un solo ajuste. */
    static final int DIFERENCIA_MAXIMA = 100_000;

    /** Longitud máxima de la nota (coincide con la columna). */
    static final int NOTA_MAXIMA = 255;

    /** Cantidad de movimientos que muestra la pantalla de ajuste. */
    static final int MOVIMIENTOS_VISIBLES = 50;

    private final ItemStockRepository itemStockRepository;
    private final MovimientoInventarioRepository movimientoRepository;
    private final FormatoLibroRepository formatoLibroRepository;

    public InventarioService(
            ItemStockRepository itemStockRepository,
            MovimientoInventarioRepository movimientoRepository,
            FormatoLibroRepository formatoLibroRepository) {
        this.itemStockRepository = itemStockRepository;
        this.movimientoRepository = movimientoRepository;
        this.formatoLibroRepository = formatoLibroRepository;
    }

    /**
     * Recupera el inventario de una presentación junto con su libro.
     *
     * @throws IllegalArgumentException si la presentación no existe,
     *                                  es digital o no tiene inventario.
     */
    @Transactional(readOnly = true)
    @PreAuthorize("hasRole('ADMIN')")
    public ItemStock buscarInventarioConLibro(Long formatoId) {
        validarIdentificador(formatoId);

        return itemStockRepository.buscarConLibroPorFormato(formatoId)
                .orElseThrow(() -> motivoSinInventario(formatoId));
    }

    /**
     * Lista los últimos ajustes de una presentación.
     */
    @Transactional(readOnly = true)
    @PreAuthorize("hasRole('ADMIN')")
    public List<MovimientoInventario> listarMovimientos(Long formatoId) {
        validarIdentificador(formatoId);

        return movimientoRepository.listarPorFormato(
                formatoId,
                PageRequest.of(0, MOVIMIENTOS_VISIBLES)
        );
    }

    /**
     * Aplica un ajuste al inventario y registra el movimiento.
     *
     * Reglas:
     * - la diferencia es obligatoria y distinta de cero;
     * - REPOSICION solo admite diferencias positivas;
     * - MERMA solo admite diferencias negativas;
     * - el inventario nunca puede quedar en negativo.
     *
     * @param formatoId   presentación física que se ajusta.
     * @param ajuste      datos capturados en el formulario.
     * @param responsable correo del administrador autenticado.
     * @return movimiento registrado.
     */
    @Transactional
    @PreAuthorize("hasRole('ADMIN')")
    public MovimientoInventario ajustar(Long formatoId,
                                        AjusteInventarioDTO ajuste,
                                        String responsable) {
        validarIdentificador(formatoId);
        validarAjuste(ajuste);

        if (responsable == null || responsable.isBlank()) {
            throw new IllegalArgumentException(
                    "No se pudo identificar al administrador que realiza el ajuste."
            );
        }

        ItemStock inventario = itemStockRepository
                .findByFormatoLibroId(formatoId)
                .orElseThrow(() -> motivoSinInventario(formatoId));

        int diferencia = ajuste.getDiferencia();
        int cantidadAnterior = inventario.getCantidad();
        long cantidadNueva = (long) cantidadAnterior + diferencia;

        if (cantidadNueva < 0) {
            throw new IllegalArgumentException(
                    "El ajuste dejaría el inventario en negativo. "
                            + "Existencias actuales: " + cantidadAnterior + "."
            );
        }

        if (cantidadNueva > Integer.MAX_VALUE) {
            throw new IllegalArgumentException(
                    "El ajuste supera la cantidad máxima de existencias."
            );
        }

        inventario.setCantidad((int) cantidadNueva);

        MovimientoInventario movimiento = new MovimientoInventario(
                inventario,
                ajuste.getMotivo(),
                diferencia,
                cantidadAnterior,
                (int) cantidadNueva,
                normalizarNota(ajuste.getNota()),
                responsable.trim()
        );

        return movimientoRepository.save(movimiento);
    }

    private void validarAjuste(AjusteInventarioDTO ajuste) {
        if (ajuste == null) {
            throw new IllegalArgumentException(
                    "Los datos del ajuste son obligatorios."
            );
        }

        if (ajuste.getMotivo() == null) {
            throw new IllegalArgumentException(
                    "Debes seleccionar el motivo del ajuste."
            );
        }

        Integer diferencia = ajuste.getDiferencia();

        if (diferencia == null || diferencia == 0) {
            throw new IllegalArgumentException(
                    "La diferencia debe ser un número entero distinto de cero."
            );
        }

        if (Math.abs((long) diferencia) > DIFERENCIA_MAXIMA) {
            throw new IllegalArgumentException(
                    "Un ajuste no puede mover más de " + DIFERENCIA_MAXIMA + " unidades."
            );
        }

        if (ajuste.getMotivo() == MotivoAjuste.REPOSICION && diferencia < 0) {
            throw new IllegalArgumentException(
                    "Una reposición debe sumar unidades (diferencia positiva)."
            );
        }

        if (ajuste.getMotivo() == MotivoAjuste.MERMA && diferencia > 0) {
            throw new IllegalArgumentException(
                    "Una merma debe restar unidades (diferencia negativa)."
            );
        }

        if (ajuste.getNota() != null
                && ajuste.getNota().trim().length() > NOTA_MAXIMA) {
            throw new IllegalArgumentException(
                    "La nota no puede superar los " + NOTA_MAXIMA + " caracteres."
            );
        }
    }

    private String normalizarNota(String nota) {
        if (nota == null || nota.isBlank()) {
            return null;
        }
        return nota.trim();
    }

    private void validarIdentificador(Long formatoId) {
        if (formatoId == null || formatoId <= 0) {
            throw new IllegalArgumentException(
                    "El identificador de la presentación no es válido."
            );
        }
    }

    /**
     * Explica por qué una presentación no tiene inventario ajustable.
     */
    private IllegalArgumentException motivoSinInventario(Long formatoId) {
        FormatoLibro formato = formatoLibroRepository
                .findById(formatoId)
                .orElse(null);

        if (formato == null) {
            return new IllegalArgumentException(
                    "La presentación comercial solicitada no existe."
            );
        }

        if (formato.getFormato() == Formato.DIGITAL) {
            return new IllegalArgumentException(
                    "Las presentaciones digitales no manejan inventario físico."
            );
        }

        return new IllegalArgumentException(
                "La presentación física no tiene inventario registrado."
        );
    }

    /**
     * Descuenta existencias físicas por una venta.
     *
     * Debe ejecutarse dentro de la transacción del checkout.
     * Registra también el movimiento de inventario.
     */
    @Transactional(propagation = Propagation.MANDATORY)
    public void descontarPorVenta(
            Long formatoId,
            int cantidad,
            String correoCliente) {

        validarIdentificador(formatoId);

        if (cantidad <= 0) {
            throw new IllegalArgumentException(
                    "La cantidad vendida debe ser mayor que cero."
            );
        }

        if (correoCliente == null || correoCliente.isBlank()) {
            throw new IllegalArgumentException(
                    "No se pudo identificar al cliente."
            );
        }

        // Bloquear el inventario durante la compra.
        ItemStock inventario = itemStockRepository
                .buscarParaCompraConBloqueo(formatoId)
                .orElseThrow(() -> new IllegalArgumentException(
                        "La presentación no tiene inventario físico."
                ));

        int cantidadAnterior = inventario.getCantidad();

        // Impedir ventas superiores a las existencias.
        if (cantidad > cantidadAnterior) {
            throw new InventarioInsuficienteException(
                    "Existencias insuficientes. Disponibles: "
                            + cantidadAnterior
            );
        }

        int cantidadNueva = cantidadAnterior - cantidad;

        inventario.setCantidad(cantidadNueva);

        // Registrar la salida por venta.
        MovimientoInventario movimiento = new MovimientoInventario(
                inventario,
                MotivoAjuste.VENTA,
                -cantidad,
                cantidadAnterior,
                cantidadNueva,
                "Salida de inventario por compra",
                correoCliente.trim()
        );

        movimientoRepository.save(movimiento);
    }

    /**
     * Reintegra existencias físicas cuando se cancela una orden.
     *
     * Debe ejecutarse dentro de la misma transacción que modifica
     * el estado de la orden, para garantizar la consistencia.
     *
     * @param formatoId presentación física adquirida.
     * @param cantidad unidades que deben reintegrarse.
     * @param ordenId orden que origina la devolución.
     * @return movimiento de inventario registrado.
     */
    @Transactional(propagation = Propagation.MANDATORY)
    public MovimientoInventario reintegrarPorCancelacion(
            Long formatoId,
            int cantidad,
            Long ordenId) {

        validarIdentificador(formatoId);

        if (cantidad <= 0) {
            throw new IllegalArgumentException(
                    "La cantidad a reintegrar debe ser mayor que cero."
            );
        }

        if (ordenId == null || ordenId <= 0) {
            throw new IllegalArgumentException(
                    "El identificador de la orden no es válido."
            );
        }

        // Bloqueo pesimista para evitar modificaciones concurrentes.
        ItemStock inventario = itemStockRepository
                .buscarParaCompraConBloqueo(formatoId)
                .orElseThrow(() -> new IllegalArgumentException(
                        "La presentación no tiene inventario físico."
                ));

        int cantidadAnterior = inventario.getCantidad();

        // Utilizamos long para evitar desbordamiento en la suma.
        long cantidadNueva = (long) cantidadAnterior + cantidad;

        if (cantidadNueva > Integer.MAX_VALUE) {
            throw new IllegalArgumentException(
                    "El reintegro supera el máximo de existencias permitido."
            );
        }

        inventario.setCantidad((int) cantidadNueva);

        // Registramos la devolución para conservar la trazabilidad.
        MovimientoInventario movimiento = new MovimientoInventario(
                inventario,
                MotivoAjuste.CORRECCION,
                cantidad,
                cantidadAnterior,
                (int) cantidadNueva,
                "Reintegro por cancelación de orden #" + ordenId,
                "sistema"
        );

        return movimientoRepository.save(movimiento);
    }

}
