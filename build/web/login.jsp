<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.Connection,java.sql.PreparedStatement,java.sql.ResultSet,java.util.Locale,cel.cellsmart.conexion.Conexion,cel.cellsmart.util.Clave"%>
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
    String correo = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String correoParam = request.getParameter("correo");
        String passwordParam = request.getParameter("password");

        correo = correoParam != null ? correoParam.trim().toLowerCase(Locale.ROOT) : "";
        String password = passwordParam != null ? passwordParam : "";

        if (correo.isEmpty() || password.isEmpty()) {
            mensaje = "Ingresa tu correo y tu contraseña.";
        } else {
            boolean autenticado = false;
            String nombreUsuario = "";

            try (Connection con = Conexion.conectar();
                 PreparedStatement ps = con.prepareStatement(
                         "SELECT nombre, password FROM usuarios WHERE correo = ?")) {
                ps.setString(1, correo);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && Clave.verificar(password, rs.getString("password"))) {
                        autenticado = true;
                        nombreUsuario = rs.getString("nombre");
                    }
                }
            } catch (Exception e) {
                application.log("Error al iniciar sesión", e);
                mensaje = "No se pudo iniciar sesión en este momento. Intenta de nuevo más tarde.";
            }

            if (autenticado) {
                // Nuevo id de sesión al autenticar (evita fijación de sesión) conservando el carrito
                request.changeSessionId();
                session.setAttribute("usuarioCorreo", correo);
                session.setAttribute("usuarioNombre", nombreUsuario != null ? nombreUsuario : "");
                response.sendRedirect(request.getContextPath() + "/catalogo.jsp");
                return;
            }

            if (mensaje.isEmpty()) {
                mensaje = "Correo o contraseña incorrectos.";
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Iniciar Sesión - Cel Cell Smart</title>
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
        .login-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 40px;
            box-shadow: 0 15px 35px rgba(0,0,0,0.2);
            transition: all 0.3s ease;
        }
        .login-card:hover {
            box-shadow: 0 20px 40px rgba(0,0,0,0.3);
        }
        .btn-gradient {
            background: linear-gradient(45deg, #00acc1, #3f51b5);
            transition: opacity 0.3s ease;
        }
        .btn-gradient:hover {
            opacity: 0.9;
        }
    </style>
</head>
<body>
    <div class="container" style="max-width: 420px; width: 100%;">
        <div class="login-card">
            <div class="center-align" style="margin-bottom: 25px;">
                <i class="material-icons indigo-text text-darken-2" style="font-size: 3.5rem;">phone_android</i>
                <h4 class="indigo-text text-darken-2" style="font-weight: 700; margin: 10px 0 5px 0;">Cel Cell Smart</h4>
                <p class="grey-text text-darken-1" style="font-size: 0.95rem;">Ingresa a tu cuenta para gestionar el inventario</p>
            </div>

            <% if (!mensaje.isEmpty()) { %>
                <div class="card-panel red lighten-4 red-text text-darken-4 center-align" style="padding: 10px; border-radius: 8px; font-size: 0.9rem;"><%= esc(mensaje) %></div>
            <% } %>

            <form action="login.jsp" method="POST">
                <div class="input-field">
                    <i class="material-icons prefix indigo-text text-darken-2">email</i>
                    <input type="email" id="correo" name="correo" class="validate" value="<%= esc(correo) %>" autocomplete="username" required>
                    <label for="correo">Correo Electrónico</label>
                </div>
                <div class="input-field" style="margin-bottom: 30px;">
                    <i class="material-icons prefix indigo-text text-darken-2">lock</i>
                    <input type="password" id="password" name="password" class="validate" autocomplete="current-password" required>
                    <label for="password">Contraseña</label>
                </div>
                <button type="submit" class="btn btn-gradient waves-effect waves-light" style="width: 100%; border-radius: 8px; height: 45px; font-size: 1rem; font-weight: bold;">Iniciar Sesión</button>
            </form>

            <div class="row" style="margin-top: 25px; margin-bottom: 0;">
                <div class="col s6 left-align"><a href="registro-usuario.jsp" class="indigo-text text-darken-2" style="font-size: 0.9rem; font-weight: 500;">Crear Cuenta</a></div>
                <div class="col s6 right-align"><a href="recuperar-password.jsp" class="grey-text text-darken-2" style="font-size: 0.9rem;">¿Olvidaste clave?</a></div>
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

