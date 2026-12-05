
package com.itson.ProyectoAplicacionesWeb.repository;

import com.itson.ProyectoAplicacionesWeb.model.EstadoOrden;
import com.itson.ProyectoAplicacionesWeb.model.OrdenCompra;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * Repositorio para la persistencia de órdenes de compra.
 */
@Repository
public interface OrdenCompraRepository
        extends JpaRepository<OrdenCompra, Long> {

    /**
     * Recupera las órdenes junto con sus usuarios
     * para el listado administrativo.
     */
    @Query("""
       SELECT o
       FROM OrdenCompra o
       JOIN FETCH o.usuario u
       ORDER BY o.fecha DESC
       """)
    List<OrdenCompra> listarConUsuarios();

    /**
     * Recupera el historial de compras de un cliente mediante
     * su correo electrónico.
     *
     * Se recuperan también los detalles, formatos y libros en una
     * sola consulta para evitar el problema de N+1 al construir
     * la respuesta de la API.
     *
     * @param correo correo del cliente autenticado.
     * @return órdenes del cliente, desde la más reciente.
     */
    @Query("""
       SELECT DISTINCT o
       FROM OrdenCompra o
       JOIN FETCH o.usuario u
       LEFT JOIN FETCH o.detalles d
       LEFT JOIN FETCH d.formatoLibro f
       LEFT JOIN FETCH f.libro l
       WHERE u.correo = :correo
       ORDER BY o.fecha DESC
       """)
    List<OrdenCompra> listarPorCorreoUsuario(@Param("correo") String correo);

    /**
     * Recupera una orden específica perteneciente al cliente
     * identificado mediante su correo electrónico.
     *
     * Recupera también los detalles, formatos y libros
     * necesarios para construir la respuesta.
     *
     * La consulta restringe el acceso simultáneamente
     * por identificador de orden y correo del propietario,
     * evitando el acceso a órdenes de otros clientes.
     *
     * @param ordenId identificador de la orden.
     * @param correo correo del cliente autenticado.
     * @return orden encontrada, si pertenece al cliente.
     */
    @Query("""
       SELECT DISTINCT o
       FROM OrdenCompra o
       JOIN FETCH o.usuario u
       LEFT JOIN FETCH o.detalles d
       LEFT JOIN FETCH d.formatoLibro f
       LEFT JOIN FETCH f.libro l
       WHERE o.id = :ordenId
         AND u.correo = :correo
       """)
    Optional<OrdenCompra> buscarOrdenPropia(
            @Param("ordenId") Long ordenId,
            @Param("correo") String correo);

    /**
     * Filtra las órdenes por estado, rango de fechas y cliente
     * (nombre o correo electrónico).
     */
    @Query("""
       SELECT o
       FROM OrdenCompra o
       JOIN FETCH o.usuario u
       WHERE (:estado IS NULL OR o.estado = :estado)
         AND (:fechaDesde IS NULL OR o.fecha >= :fechaDesde)
         AND (:fechaHasta IS NULL OR o.fecha <= :fechaHasta)
         AND (:cliente IS NULL OR :cliente = '' OR 
              LOWER(u.nombre) LIKE LOWER(CONCAT('%', :cliente, '%')) OR
              LOWER(u.correo) LIKE LOWER(CONCAT('%', :cliente, '%')))
       ORDER BY o.fecha DESC
       """)
    List<OrdenCompra> filtrar(@Param("estado") EstadoOrden estado,
                              @Param("fechaDesde") LocalDateTime fechaDesde,
                              @Param("fechaHasta") LocalDateTime fechaHasta,
                              @Param("cliente") String cliente);

    /**
     * Cuenta las órdenes que tienen un estado específico.
     *
     * Spring Data JPA genera la consulta automáticamente
     * a partir del nombre del método.
     *
     * @param estado estado de las órdenes que se contarán.
     * @return cantidad de órdenes con ese estado.
     */
    long countByEstado(EstadoOrden estado);
    /**
     * Cuenta las órdenes registradas dentro de un rango de fechas.
     */
    long countByFechaBetween(LocalDateTime desde, LocalDateTime hasta);

    /**
     * Recupera una orden con bloqueo de escritura.
     *
     * Permite verificar y modificar su estado dentro
     * de una transacción sin cancelaciones simultáneas.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("""
       SELECT o
       FROM OrdenCompra o
       WHERE o.id = :ordenId
       """)
    Optional<OrdenCompra> buscarParaActualizarEstadoConBloqueo(
            @Param("ordenId") Long ordenId
    );

    /**
     * Suma el total de las órdenes de un periodo, sin contar
     * las que tengan el estado indicado (normalmente CANCELADO).
     *
     * @return suma de totales, o null si no hay órdenes en el periodo.
     */
    @Query("""
            SELECT SUM(o.total)
            FROM OrdenCompra o
            WHERE o.fecha >= :desde
              AND o.fecha <= :hasta
              AND o.estado <> :excluido
            """)
    BigDecimal sumarVentas(@Param("desde") LocalDateTime desde,
                           @Param("hasta") LocalDateTime hasta,
                           @Param("excluido") EstadoOrden excluido);

}
