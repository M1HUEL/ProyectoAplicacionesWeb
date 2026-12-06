package com.itson.ProyectoAplicacionesWeb.config;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

import com.itson.ProyectoAplicacionesWeb.model.Rol;
import com.itson.ProyectoAplicacionesWeb.model.Usuario;
import com.itson.ProyectoAplicacionesWeb.repository.UsuarioRepository;

/**
 * Configuración para la creación del usuario administrador inicial.
 *
 * Al iniciar la aplicación, verifica si existe la cuenta administrativa
 * predeterminada. Si no existe, la registra en la base de datos.
 *
 * Las credenciales son de demostración. En un entorno real deben
 * reemplazarse por una contraseña segura.
 */
@Configuration
public class DataInitializer {

    private static final String CORREO_ADMIN = "admin@raudskinna.com";
    private static final String CONTRASENA_ADMIN = "admin123";

    @Bean
    CommandLineRunner init(
            UsuarioRepository usuarioRepository,
            PasswordEncoder passwordEncoder) {

        return args -> {

            // Evitamos crear nuevamente la cuenta en cada inicio.
            if (!usuarioRepository.existsByCorreo(CORREO_ADMIN)) {

                // Creamos el administrador con los datos iniciales.
                Usuario admin = new Usuario();
                admin.setNombre("Administrador");
                admin.setCorreo(CORREO_ADMIN);

                // BCrypt genera el hash antes de almacenar la contraseña.
                // La contraseña original no se guarda en MySQL.
                admin.setContrasena(
                        passwordEncoder.encode(CONTRASENA_ADMIN)
                );

                // Asignamos explícitamente los privilegios administrativos.
                admin.setRol(Rol.ADMIN);

                // Guardamos el registro mediante Spring Data JPA.
                usuarioRepository.save(admin);

                // Confirmamos la creación sin mostrar credenciales.
                System.out.println(
                        "Usuario administrador inicial creado correctamente."
                );
            }
        };
    }
}
