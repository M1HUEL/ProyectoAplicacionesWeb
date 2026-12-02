package com.itson.ProyectoAplicacionesWeb.controller;

import java.util.List;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.itson.ProyectoAplicacionesWeb.model.Usuario;
import com.itson.ProyectoAplicacionesWeb.service.UsuarioService;

/**
 * Consulta de cuentas dentro del panel administrativo.
 *
 * Las vistas administrador-usuarios y administrador-usuarios-detalle muestran únicamente
 * datos públicos de la cuenta; la contraseña nunca se expone al modelo.
 */
@Controller
@RequestMapping("/admin/usuarios")
@PreAuthorize("hasRole('ADMIN')")
public class UsuarioController {

    private final UsuarioService usuarioService;

    public UsuarioController(UsuarioService usuarioService) {
        this.usuarioService = usuarioService;
    }

    /**
     * Muestra el listado de cuentas registradas.
     */
    @GetMapping
    public String listar(Model model) {
        List<UsuarioResponse> usuarios = usuarioService.listarTodos()
                .stream()
                .map(UsuarioResponse::desde)
                .toList();

        model.addAttribute("usuarios", usuarios);
        return "administrador-usuarios";
    }

    /**
     * Muestra el detalle de una cuenta.
     */
    @GetMapping("/{id}")
    public String ver(
            @PathVariable Long id,
            Model model,
            RedirectAttributes redirectAttributes) {

        return usuarioService.buscarPorId(id)
                .map(UsuarioResponse::desde)
                .map(usuario -> {
                    model.addAttribute("usuario", usuario);
                    return "administrador-usuarios-detalle";
                })
                .orElseGet(() -> {
                    redirectAttributes.addFlashAttribute(
                            "error", "El usuario solicitado no existe.");
                    return "redirect:/admin/usuarios";
                });
    }

    /**
     * Representación pública de una cuenta.
     * Nunca expone la contraseña almacenada.
     */
    public record UsuarioResponse(
            Long id,
            String nombre,
            String correo,
            String rol) {

        public static UsuarioResponse desde(Usuario usuario) {
            return new UsuarioResponse(
                    usuario.getId(),
                    usuario.getNombre(),
                    usuario.getCorreo(),
                    usuario.getRol() == null ? null : usuario.getRol().name()
            );
        }
    }
}
