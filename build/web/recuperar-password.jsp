<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.Connection,java.sql.PreparedStatement,java.util.Locale,cel.cellsmart.conexion.Conexion,cel.cellsmart.util.Clave"%>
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
    String correo = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String correoParam = request.getParameter("correo");
        String nuevoPassParam = request.getParameter("nuevo_password");

        correo = correoParam != null ? correoParam.trim().toLowerCase(Locale.ROOT) : "";
        String nuevoPass = nuevoPassParam != null ? nuevoPassParam : "";

        if (correo.isEmpty() || nuevoPass.isEmpty()) {
            mensaje = "Ingresa el correo del administrador y la nueva contraseña.";
            colorMensaje = "orange";
        } else if (nuevoPass.length() < 8) {
            mensaje = "La nueva contraseña debe tener al menos 8 caracteres.";
            colorMensaje = "orange";
        } else {
            try (Connection con = Conexion.conectar();
                 PreparedStatement ps = con.prepareStatement(
                         "UPDATE usuarios SET password = ? WHERE correo = ? AND rol = 'admin'")) {
                ps.setString(1, Clave.hashear(nuevoPass));
                ps.setString(2, correo);
                int filas = ps.executeUpdate();

                if (filas > 0) {
                    mensaje = "¡Contraseña de administrador actualizada con éxito!";
                    colorMensaje = "green";
                    correo = "";
                } else {
                    mensaje = "No se encontró una cuenta de administrador con ese correo.";
                    colorMensaje = "orange";
                }
            } catch (Exception e) {
                application.log("Error al restablecer contraseña de admin", e);
                mensaje = "No se pudo actualizar la contraseña. Verifica la conexión a la base de datos.";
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
    <title>Recuperar Clave Admin - Cel Cell Smart</title>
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
            max-width: 450px;
            width: 100%;
        }
        .btn-gradient {
            background: linear-gradient(45deg, #00acc1, #3f51b5);
        }
    </style>
</head>
<body>
    <div class="form-card">
        <div class="center-align" style="margin-bottom: 25px;">
            <i class="material-icons indigo-text text-darken-2" style="font-size: 3rem;">lock_reset</i>
            <h4 class="indigo-text text-darken-2" style="font-weight: 700; margin: 10px 0 5px 0;">Recuperar Clave Admin</h4>
            <p class="grey-text text-darken-1" style="font-size: 0.95rem;">Restablece la contraseña del administrador</p>
        </div>

        <% if (!mensaje.isEmpty()) { %>
            <div class="card-panel <%= colorMensaje %> lighten-4 center-align" style="padding: 10px; border-radius: 8px; color: #000; font-size: 0.9rem;"><%= esc(mensaje) %></div>
        <% } %>

        <form action="recuperar-password.jsp" method="POST">
            <div class="input-field">
                <i class="material-icons prefix indigo-text text-darken-2">email</i>
                <input type="email" id="correo" name="correo" value="<%= esc(correo) %>" required>
                <label for="correo">Correo del Administrador</label>
            </div>
            <div class="input-field" style="margin-bottom: 25px;">
                <i class="material-icons prefix indigo-text text-darken-2">lock</i>
                <input type="password" id="nuevo_password" name="nuevo_password" minlength="8" required>
                <label for="nuevo_password">Nueva Contraseña (mínimo 8 caracteres)</label>
            </div>
            <button type="submit" class="btn btn-gradient waves-effect waves-light" style="width: 100%; border-radius: 8px; height: 45px; font-weight: bold;">Actualizar Contraseña</button>
        </form>

        <div class="center-align" style="margin-top: 25px;">
            <a href="adminlogin.jsp" class="indigo-text text-darken-2" style="font-weight: 500;">Volver al Acceso Admin</a>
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