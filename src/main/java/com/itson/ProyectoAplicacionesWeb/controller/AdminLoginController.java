package com.itson.ProyectoAplicacionesWeb.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * Controlador de autenticación del panel administrativo.
 */
@Controller
public class AdminLoginController {

    @GetMapping("/admin/login")
    public String login() {
        return "admin-login";
    }

    @GetMapping("/")
    public String raiz() {
        return "redirect:/admin";
    }
}
