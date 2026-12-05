
package com.itson.ProyectoAplicacionesWeb.service;

import com.itson.ProyectoAplicacionesWeb.model.*;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@DataJpaTest
@ActiveProfiles("integrationtest")
@Import({OrdenCompraService.class, InventarioService.class})
class CancelacionOrdenPersistenciaTest {

    @Autowired
    private EntityManager entityManager;

    @Autowired
    private OrdenCompraService ordenCompraService;

    @Autowired
    private PlatformTransactionManager transactionManager;

    @Test
    @WithMockUser(roles = "ADMIN")
    void cancelarOrdenFisica_reintegraStockEnBaseDeDatos() {

        // Crear datos ficticios exclusivamente en H2.
        Categoria categoria = new Categoria("Terror de prueba");
        Editorial editorial = new Editorial("Editorial de prueba", null);

        entityManager.persist(categoria);
        entityManager.persist(editorial);

        Libro libro = new Libro(
                "Libro para prueba de cancelación",
                "TEST-CANCEL-001",
                categoria,
                editorial
        );
        entityManager.persist(libro);

        FormatoLibro formato = new FormatoLibro(
                libro,
                Formato.PASTA_DURA,
                new BigDecimal("350.00")
        );
        entityManager.persist(formato);

        // El checkout ya descontó una unidad:
        // originalmente había 3 y ahora quedan 2.
        ItemStock inventario = new ItemStock(formato, 2, 1);
        entityManager.persist(inventario);

        Usuario cliente = new Usuario(
                null,
                "Cliente de prueba",
                "cancelacion@raudskinna.test",
                "hash-de-prueba",
                Rol.USER
        );
        entityManager.persist(cliente);

        OrdenCompra orden = new OrdenCompra(
                cliente,
                new BigDecimal("350.00")
        );
        entityManager.persist(orden);

        DetalleOrden detalle = new DetalleOrden(
                orden,
                formato,
                1,
                new BigDecimal("350.00")
        );
        entityManager.persist(detalle);

        Long ordenId = orden.getId();
        Long inventarioId = inventario.getId();

        entityManager.flush();
        entityManager.clear();

        // Ejecutar la lógica real de cancelación.
        ordenCompraService.actualizarEstado(
                ordenId,
                EstadoOrden.CANCELADO
        );

        entityManager.flush();
        entityManager.clear();

        // Recuperar los datos desde H2.
        OrdenCompra ordenActualizada =
                entityManager.find(OrdenCompra.class, ordenId);

        ItemStock inventarioActualizado =
                entityManager.find(ItemStock.class, inventarioId);

        assertEquals(
                EstadoOrden.CANCELADO,
                ordenActualizada.getEstado()
        );

        // La unidad comprada debe regresar al inventario.
        assertEquals(3, inventarioActualizado.getCantidad());

        // Debe existir un movimiento de devolución.
        List<MovimientoInventario> movimientos =
                entityManager.createQuery(
                                """
                                SELECT m FROM MovimientoInventario m
                                WHERE m.itemStock.id = :inventarioId
                                """,
                                MovimientoInventario.class
                        )
                        .setParameter("inventarioId", inventarioId)
                        .getResultList();

        assertEquals(1, movimientos.size());

        MovimientoInventario movimiento = movimientos.get(0);

        assertEquals(MotivoAjuste.CORRECCION, movimiento.getMotivo());
        assertEquals(1, movimiento.getDiferencia());
        assertEquals(2, movimiento.getCantidadAnterior());
        assertEquals(3, movimiento.getCantidadNueva());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
    void cancelarOrden_siFallaTransaccion_revierteTodosLosCambios() {

        TransactionTemplate transaccion =
                new TransactionTemplate(transactionManager);

        // 1. Preparar y confirmar los datos iniciales en H2.
        long[] ids = transaccion.execute(estado -> {

            Categoria categoria = new Categoria("Terror rollback");
            Editorial editorial =
                    new Editorial("Editorial rollback", null);

            entityManager.persist(categoria);
            entityManager.persist(editorial);

            Libro libro = new Libro(
                    "Libro para prueba rollback",
                    "TEST-ROLLBACK-001",
                    categoria,
                    editorial
            );
            entityManager.persist(libro);

            FormatoLibro formato = new FormatoLibro(
                    libro,
                    Formato.PASTA_DURA,
                    new BigDecimal("350.00")
            );
            entityManager.persist(formato);

            ItemStock stock = new ItemStock(formato, 2, 1);
            entityManager.persist(stock);

            Usuario cliente = new Usuario(
                    null,
                    "Cliente rollback",
                    "rollback@raudskinna.test",
                    "hash-de-prueba",
                    Rol.USER
            );
            entityManager.persist(cliente);

            OrdenCompra orden = new OrdenCompra(
                    cliente,
                    new BigDecimal("350.00")
            );
            entityManager.persist(orden);

            entityManager.persist(new DetalleOrden(
                    orden,
                    formato,
                    1,
                    new BigDecimal("350.00")
            ));

            entityManager.flush();

            return new long[]{orden.getId(), stock.getId()};
        });

        assertNotNull(ids);

        Long ordenId = ids[0];
        Long stockId = ids[1];

        // 2. Cancelar la orden y provocar un fallo posterior.
        assertThrows(
                IllegalStateException.class,
                () -> transaccion.executeWithoutResult(estado -> {

                    ordenCompraService.actualizarEstado(
                            ordenId,
                            EstadoOrden.CANCELADO
                    );

                    entityManager.flush();

                    // Simula un fallo antes de confirmar
                    // la transacción completa.
                    throw new IllegalStateException(
                            "Error controlado para verificar rollback"
                    );
                })
        );

        // 3. Abrir una nueva transacción y consultar H2.
        transaccion.executeWithoutResult(estado -> {

            entityManager.clear();

            OrdenCompra orden =
                    entityManager.find(OrdenCompra.class, ordenId);

            ItemStock stock =
                    entityManager.find(ItemStock.class, stockId);

            // El cambio de estado debe haberse revertido.
            assertEquals(
                    EstadoOrden.PENDIENTE,
                    orden.getEstado()
            );

            // Las existencias originales deben conservarse.
            assertEquals(2, stock.getCantidad());

            // El movimiento de reintegro tampoco debe existir.
            Long movimientos = entityManager.createQuery(
                            """
                            SELECT COUNT(m)
                            FROM MovimientoInventario m
                            WHERE m.itemStock.id = :stockId
                            """,
                            Long.class
                    )
                    .setParameter("stockId", stockId)
                    .getSingleResult();

            assertEquals(0L, movimientos);
        });
    }

}
