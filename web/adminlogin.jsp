<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.Connection,java.sql.PreparedStatement,java.sql.ResultSet,java.util.Locale,cel.cellsmart.conexion.Conexion,cel.cellsmart.util.Clave"%>
<%!
    private static String esc(Object valor) {
        if (valor == null) {
            return "";
        }
        String s = valor.toString();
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

    String accion = request.getParameter("accion");
    if ("salir".equalsIgnoreCase(accion)) {
        session.removeAttribute("rol");
        session.removeAttribute("perfil");
        session.removeAttribute("usuarioAdmin");
        session.removeAttribute("usuarioAdminNombre");
        response.sendRedirect("index.jsp?msg=admin_salir");
        return;
    }

    Object rolActual = session.getAttribute("rol");
    if (rolActual == null) {
        rolActual = session.getAttribute("perfil");
    }
    boolean yaEsAdmin = rolActual != null && "admin".equalsIgnoreCase(rolActual.toString().trim());

    String error = "";
    String correoIngresado = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String correoParam = request.getParameter("correo");
        String claveIngresada = request.getParameter("password");

        correoIngresado = correoParam != null ? correoParam.trim().toLowerCase(Locale.ROOT) : "";
        String claveLimpia = claveIngresada != null ? claveIngresada : "";

        if (correoIngresado.isEmpty() || claveLimpia.isEmpty()) {
            error = "Ingresa tu correo de administrador y tu contraseña.";
        } else {
            boolean autenticado = false;
            String nombreAdmin = "";

            try (Connection con = Conexion.conectar();
                 PreparedStatement ps = con.prepareStatement(
                         "SELECT id, nombre, password FROM usuarios WHERE correo = ? AND rol = 'admin' AND estado = 'activo'")) {
                ps.setString(1, correoIngresado);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        int idAdmin = rs.getInt("id");
                        nombreAdmin = rs.getString("nombre");
                        String hashGuardado = rs.getString("password");

                        if (Clave.verificar(claveLimpia, hashGuardado)) {
                            autenticado = true;
                        } else if ("admin123".equals(hashGuardado) && "admin123".equals(claveLimpia)) {
                            // Migra el password inicial del script SQL a hash en el primer ingreso
                            try (PreparedStatement upd = con.prepareStatement(
                                    "UPDATE usuarios SET password = ? WHERE id = ?")) {
                                upd.setString(1, Clave.hashear(claveLimpia));
                                upd.setInt(2, idAdmin);
                                upd.executeUpdate();
                            }
                            autenticado = true;
                        }
                    }
                }
            } catch (Exception e) {
                application.log("Error en inicio de sesión de administrador", e);
                error = "No se pudo consultar la base de datos. Verifica que MySQL y la BD cel_cell_smart estén activos.";
            }

            if (autenticado) {
                request.changeSessionId();
                session.setAttribute("rol", "admin");
                session.setAttribute("usuarioAdmin", correoIngresado);
                session.setAttribute("usuarioAdminNombre", nombreAdmin != null ? nombreAdmin : "Administrador");
                response.sendRedirect("index.jsp?msg=admin_activo");
                return;
            }

            if (error.isEmpty()) {
                error = "Correo o contraseña de administrador incorrectos.";
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Acceso Admin - Cel Cell Smart</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/materialize/1.0.0/css/materialize.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(135deg, #00acc1, #3f51b5);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            margin: 0;
        }
        main {
            flex: 1 0 auto;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px 16px;
        }
        .login-card {
            width: 100%;
            max-width: 420px;
            background: #ffffff;
            border-radius: 14px;
            padding: 28px 26px;
            box-shadow: 0 14px 34px rgba(0, 0, 0, 0.18);
        }
        .btn-login {
            width: 100%;
            background: linear-gradient(45deg, #00acc1, #3f51b5);
            border-radius: 8px;
            font-weight: bold;
        }
        .aviso-error {
            background: #ffebee;
            color: #b71c1c;
            padding: 10px 12px;
            border-radius: 8px;
            font-size: 0.9rem;
            font-weight: 600;
            margin-bottom: 16px;
        }
        .aviso-activo {
            background: #e8f5e9;
            color: #1b5e20;
            padding: 12px;
            border-radius: 8px;
            font-size: 0.9rem;
            font-weight: 600;
            margin-bottom: 16px;
        }
        .datos-prueba {
            margin-top: 18px;
            padding: 12px;
            background: #f4f6f9;
            border-radius: 8px;
            font-size: 0.85rem;
            color: #455a64;
        }
    </style>
</head>
<body>
    <main>
        <div class="login-card">
            <div class="center-align" style="margin-bottom: 18px;">
                <i class="material-icons medium indigo-text text-darken-2">phone_android</i>
                <h5 style="margin: 6px 0 4px 0; font-weight: 700; color: #283593;">Cel Cell Smart</h5>
                <p class="grey-text text-darken-1" style="margin: 0; font-size: 0.9rem;">Acceso administrativo</p>
            </div>

            <% if (yaEsAdmin) { %>
                <div class="aviso-activo">
                    Sesión de administrador activa.
                    <div style="margin-top: 8px; display: flex; gap: 8px; flex-wrap: wrap;">
                        <a href="index.jsp" class="btn-small indigo darken-2 waves-effect waves-light">Ir a Inicio</a>
                        <a href="admincatalogo.jsp" class="btn-small teal darken-1 waves-effect waves-light">Actualizar Catálogo</a>
                        <a href="adminlogin.jsp?accion=salir" class="btn-small red darken-2 waves-effect waves-light">Salir Admin</a>
                    </div>
                </div>
            <% } %>

            <% if (!error.isEmpty()) { %>
                <div class="aviso-error"><%= esc(error) %></div>
            <% } %>

            <form action="adminlogin.jsp" method="post">
                <div class="input-field">
                    <i class="material-icons prefix">email</i>
                    <input type="email" id="correo" name="correo" value="<%= esc(correoIngresado) %>" required>
                    <label for="correo">Correo Electrónico</label>
                </div>

                <div class="input-field">
                    <i class="material-icons prefix">lock</i>
                    <input type="password" id="password" name="password" required>
                    <label for="password">Contraseña</label>
                </div>

                <button type="submit" class="btn btn-login waves-effect waves-light">
                    Iniciar Sesión
                </button>
            </form>

            <div class="center-align" style="margin-top: 14px; display: flex; justify-content: space-between; gap: 10px; flex-wrap: wrap;">
                <a href="index.jsp" class="indigo-text text-darken-2" style="font-size: 0.9rem;">Volver a Inicio</a>
                <a href="recuperar-password.jsp" class="grey-text text-darken-2" style="font-size: 0.9rem;">¿Olvidaste tu clave?</a>
            </div>

            <div class="datos-prueba">
                <strong>Cuenta admin en BD (<code>cel_cell_smart</code>):</strong><br>
                Correo: <code>admin@celcellsmart.com</code><br>
                Contraseña inicial: <code>admin123</code>
            </div>
        </div>
    </main>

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