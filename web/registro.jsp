<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.Connection,java.sql.PreparedStatement,java.sql.ResultSet,java.sql.SQLIntegrityConstraintViolationException,java.util.Locale,cel.cellsmart.conexion.Conexion,cel.cellsmart.util.Clave"%>
<%!
    private static String esc(String s) {
        if (s == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(s.length() + 16);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '&':  sb.append("&amp;");  break;
                case '<':  sb.append("&lt;");   break;
                case '>':  sb.append("&gt;");   break;
                case '"':  sb.append("&quot;"); break;
                case '\'': sb.append("&#39;");  break;
                default:   sb.append(c);
            }
        }
        return sb.toString();
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    String mensaje = "";
    String colorMensaje = "";
    String nombre = "";
    String correo = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String nombreParam = request.getParameter("nombre");
        String correoParam = request.getParameter("correo");
        String passwordParam = request.getParameter("password");

        nombre = nombreParam != null ? nombreParam.trim() : "";
        correo = correoParam != null ? correoParam.trim().toLowerCase(Locale.ROOT) : "";
        String password = passwordParam != null ? passwordParam : "";

        if (nombre.isEmpty() || correo.isEmpty() || password.isEmpty()) {
            mensaje = "Completa todos los campos.";
            colorMensaje = "orange";
        } else if (!correo.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
            mensaje = "El correo electrónico no es válido.";
            colorMensaje = "orange";
        } else if (password.length() < 8) {
            mensaje = "La contraseña debe tener al menos 8 caracteres.";
            colorMensaje = "orange";
        } else {
            try (Connection con = Conexion.conectar();
                 PreparedStatement check = con.prepareStatement("SELECT 1 FROM usuarios WHERE correo = ?")) {

                check.setString(1, correo);
                boolean existe;
                try (ResultSet rs = check.executeQuery()) {
                    existe = rs.next();
                }

                if (existe) {
                    mensaje = "El correo ya está registrado en el sistema.";
                    colorMensaje = "orange";
                } else {
                    try (PreparedStatement ps = con.prepareStatement(
                            "INSERT INTO usuarios (nombre, correo, password) VALUES (?, ?, ?)")) {
                        ps.setString(1, nombre);
                        ps.setString(2, correo);
                        ps.setString(3, Clave.hashear(password));
                        ps.executeUpdate();
                    }
                    mensaje = "¡Registro exitoso! Ya puedes iniciar sesión.";
                    colorMensaje = "green";
                    nombre = "";
                    correo = "";
                }
            } catch (SQLIntegrityConstraintViolationException e) {
                mensaje = "El correo ya está registrado en el sistema.";
                colorMensaje = "orange";
            } catch (Exception e) {
                application.log("Error al registrar usuario", e);
                mensaje = "No se pudo completar el registro. Intenta de nuevo más tarde.";
                colorMensaje = "red";
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Registro - Cel Cell Smart</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/materialize/1.0.0/css/materialize.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(135deg, #00acc1 0%, #3f51b5 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .form-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 40px;
            box-shadow: 0 15px 35px rgba(0,0,0,0.2);
        }
        .btn-gradient {
            background: linear-gradient(45deg, #00acc1, #3f51b5);
        }
    </style>
</head>
<body>
    <div class="container" style="max-width: 450px; width: 100%;">
        <div class="form-card">
            <div class="center-align" style="margin-bottom: 25px;">
                <i class="material-icons indigo-text text-darken-2" style="font-size: 3rem;">person_add</i>
                <h4 class="indigo-text text-darken-2" style="font-weight: 700; margin: 10px 0 5px 0;">Crear Cuenta</h4>
                <p class="grey-text text-darken-1" style="font-size: 0.95rem;">Regístrate para acceder al sistema</p>
            </div>

            <% if (!mensaje.isEmpty()) { %>
                <div class="card-panel <%= colorMensaje %> lighten-4 center-align" style="padding: 10px; border-radius: 8px; color: #000; font-size: 0.9rem;"><%= mensaje %></div>
            <% } %>

            <form action="registro-usuario.jsp" method="POST">
                <div class="input-field">
                    <i class="material-icons prefix indigo-text text-darken-2">person</i>
                    <input type="text" id="nombre" name="nombre" value="<%= esc(nombre) %>" autocomplete="name" required>
                    <label for="nombre">Nombre Completo</label>
                </div>
                <div class="input-field">
                    <i class="material-icons prefix indigo-text text-darken-2">email</i>
                    <input type="email" id="correo" name="correo" value="<%= esc(correo) %>" autocomplete="email" required>
                    <label for="correo">Correo Electrónico</label>
                </div>
                <div class="input-field" style="margin-bottom: 25px;">
                    <i class="material-icons prefix indigo-text text-darken-2">lock</i>
                    <input type="password" id="password" name="password" minlength="8" autocomplete="new-password" required>
                    <label for="password">Contraseña (mínimo 8 caracteres)</label>
                </div>
                <button type="submit" class="btn btn-gradient waves-effect waves-light" style="width: 100%; border-radius: 8px; height: 45px; font-weight: bold;">Registrarse</button>
            </form>

            <div class="center-align" style="margin-top: 25px;">
                <a href="login.jsp" class="indigo-text text-darken-2" style="font-weight: 500;">¿Ya tienes cuenta? Inicia sesión</a>
            </div>
        </div>
    </div>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/materialize/1.0.0/js/materialize.min.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            if (window.M) {
                M.updateTextFields();
            }
        });
    </script>
</body>
</html>