<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    Object rolNav = session.getAttribute("rol");
    if (rolNav == null) {
        rolNav = session.getAttribute("perfil");
    }
    boolean adminActivoNav = rolNav != null && "admin".equalsIgnoreCase(rolNav.toString().trim());
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Cel Cell Smart - Inicio</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/materialize/1.0.0/css/materialize.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <style>
        body { background: #f4f6f9; display: flex; min-height: 100vh; flex-direction: column; }
        main { flex: 1 0 auto; }
        .hero { background: linear-gradient(135deg, #3f51b5, #00acc1); color: white; padding: 80px 0; border-radius: 0 0 24px 24px; margin-bottom: 40px; }
        .btn-gradient { background: linear-gradient(45deg, #00acc1, #3f51b5); }
    </style>
</head>
<body>
    <nav class="indigo darken-2">
        <div class="nav-wrapper container">
            <a href="index.jsp" class="brand-logo"><i class="material-icons">phone_android</i>Cel Cell Smart</a>
            <ul class="right hide-on-med-and-down">
                <li><a href="index.jsp">Inicio</a></li>
                <li><a href="catalogo.jsp">Catálogo</a></li>
                <li><a href="carrito.jsp"><i class="material-icons left">shopping_cart</i>Carrito</a></li>
                <% if (adminActivoNav) { %>
                    <li><a href="admincatalogo.jsp" class="cyan-text text-lighten-4"><i class="material-icons left">edit</i>Actualizar Catálogo</a></li>
                    <li><a href="adminlogin.jsp?accion=salir">Salir Admin</a></li>
                <% } else { %>
                    <li><a href="adminlogin.jsp" class="cyan-text text-lighten-4">Acceso Admin</a></li>
                <% } %>
            </ul>
        </div>
    </nav>

    <main>
        <div class="hero center-align">
            <div class="container">
                <h1 style="font-weight: 700; margin-top: 0;">Cel Cell Smart</h1>
                <p style="font-size: 1.25rem; margin-bottom: 30px;">Tu tienda de confianza en equipos móviles y accesorios al mejor precio.</p>
                <a href="catalogo.jsp" class="btn btn-gradient waves-effect waves-light btn-large" style="border-radius: 8px; font-weight: bold;">
                    <i class="material-icons left">store</i>Ver Catálogo Completo
                </a>
            </div>
        </div>

        <div class="container" style="margin-bottom: 60px;">
            <div class="row">
                <div class="col s12 m4">
                    <div class="card-panel center-align z-depth-2" style="border-radius: 12px;">
                        <i class="material-icons large indigo-text text-darken-2">phone_iphone</i>
                        <h5>Variedad de Modelos</h5>
                        <p class="grey-text">Encuentra los mejores smartphones y marcas del mercado actual.</p>
                    </div>
                </div>
                <div class="col s12 m4">
                    <div class="card-panel center-align z-depth-2" style="border-radius: 12px;">
                        <i class="material-icons large cyan-text text-darken-2">local_shipping</i>
                        <h5>Disponibilidad Real</h5>
                        <p class="grey-text">Control de stock en tiempo real y transacciones seguras.</p>
                    </div>
                </div>
                <div class="col s12 m4">
                    <div class="card-panel center-align z-depth-2" style="border-radius: 12px;">
                        <i class="material-icons large indigo-text text-darken-2">verified_user</i>
                        <h5>Panel Administrativo</h5>
                        <p class="grey-text">Gestión centralizada para el registro y control de inventario.</p>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <footer class="page-footer indigo darken-3">
        <div class="container center-align">
            <p class="white-text" style="margin: 0; padding: 15px 0;">© 2026 Cel Cell Smart - Análisis y Desarrollo de Software</p>
        </div>
    </footer>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/materialize/1.0.0/js/materialize.min.js"></script>
</body>
</html>