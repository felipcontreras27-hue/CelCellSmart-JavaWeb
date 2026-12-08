<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.ArrayList,java.util.List,java.util.Locale,java.util.Map,servlet.AdminCatalogoServlet"%>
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

    private static double aDouble(Object valor) {
        if (valor instanceof Number) {
            return ((Number) valor).doubleValue();
        }
        if (valor != null) {
            try {
                return Double.parseDouble(valor.toString().trim().replace(",", "."));
            } catch (NumberFormatException e) {
                return 0.0;
            }
        }
        return 0.0;
    }

    private static String textoLimpio(Object valor, String defecto) {
        if (valor == null) {
            return defecto;
        }
        String s = valor.toString().trim();
        return s.isEmpty() ? defecto : s;
    }
%>
<%
    Object rolObj = session.getAttribute("rol");
    if (rolObj == null) {
        rolObj = session.getAttribute("perfil");
    }
    boolean esAdmin = rolObj != null && "admin".equalsIgnoreCase(rolObj.toString().trim());
    if (!esAdmin) {
        response.sendRedirect("catalogo.jsp?msg=sin_permiso");
        return;
    }

    List productos = AdminCatalogoServlet.obtenerProductosBD();
    if (productos.isEmpty()) {
        productos = AdminCatalogoServlet.catalogoBase();
    }
    session.setAttribute("productosCatalogo", productos);

    String msg = request.getParameter("msg");
    String aviso = "";
    if ("agregado".equalsIgnoreCase(msg)) {
        aviso = "Producto e imagen agregados al catálogo en cel_cell_smart.";
    } else if ("eliminado".equalsIgnoreCase(msg)) {
        aviso = "Producto eliminado del catálogo en cel_cell_smart.";
    } else if ("guardado".equalsIgnoreCase(msg)) {
        aviso = "Cambios del catálogo guardados en cel_cell_smart.";
    } else if ("error_nombre".equalsIgnoreCase(msg)) {
        aviso = "Debes ingresar el nombre del producto.";
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Actualizar Catálogo - Cel Cell Smart</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/materialize/1.0.0/css/materialize.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .box-card { background: #fff; border-radius: 14px; padding: 24px; box-shadow: 0 8px 24px rgba(0,0,0,.07); margin-bottom: 24px; }
        .thumb-img { width: 72px; height: 72px; object-fit: cover; border-radius: 8px; border: 1px solid #e0e0e0; }
        .aviso-ok { background: #e8f5e9; color: #1b5e20; padding: 12px 16px; border-radius: 8px; font-weight: bold; margin-bottom: 20px; }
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
                <li><a href="adminlogin.jsp?accion=salir">Salir Admin</a></li>
            </ul>
        </div>
    </nav>

    <div class="container" style="margin-top: 32px; margin-bottom: 48px;">
        <h4 class="indigo-text text-darken-2" style="font-weight: 700;">Actualizar Catálogo</h4>

        <% if (!aviso.isEmpty()) { %>
            <div class="aviso-ok"><%= esc(aviso) %></div>
        <% } %>

        <div class="box-card">
            <h5 class="indigo-text text-darken-2" style="margin-top: 0;">Agregar producto al catálogo</h5>
            <form action="AdminCatalogoServlet" method="post" enctype="multipart/form-data">
                <input type="hidden" name="accion" value="agregar">
                <div class="row" style="margin-bottom: 0;">
                    <div class="input-field col s12 m6">
                        <input type="text" id="nombre" name="nombre" required>
                        <label for="nombre">Nombre del objeto</label>
                    </div>
                    <div class="input-field col s12 m6">
                        <input type="number" id="precio" name="precio" step="0.01" min="0" required>
                        <label for="precio">Precio ($)</label>
                    </div>
                    <div class="input-field col s12">
                        <input type="text" id="descripcion" name="descripcion" required>
                        <label for="descripcion">Descripción del producto</label>
                    </div>
                    <div class="file-field input-field col s12">
                        <div class="btn indigo darken-2">
                            <span>Imagen</span>
                            <input type="file" name="imagenArchivo" accept="image/*" required>
                        </div>
                        <div class="file-path-wrapper">
                            <input class="file-path validate" type="text" placeholder="Selecciona una imagen (JPG, PNG, WEBP)">
                        </div>
                    </div>
                </div>
                <button type="submit" class="btn waves-effect waves-light indigo darken-2">
                    <i class="material-icons left">add_circle</i>Agregar a Catálogo
                </button>
            </form>
        </div>

        <div class="box-card">
            <h5 class="indigo-text text-darken-2" style="margin-top: 0;">Productos actuales en el catálogo</h5>

            <form action="AdminCatalogoServlet" method="post" enctype="multipart/form-data">
                <input type="hidden" name="accion" value="guardar_todo">
                <input type="hidden" name="totalItems" value="<%= productos.size() %>">

                <%
                    for (int i = 0; i < productos.size(); i++) {
                        Map p = (Map) productos.get(i);
                        String idP = textoLimpio(p.get("id"), String.valueOf(i + 1));
                        String nomP = textoLimpio(p.get("nombre"), "");
                        String modP = textoLimpio(p.get("modelo"), nomP);
                        String preP = String.format(Locale.US, "%.2f", aDouble(p.get("precio")));
                        String descP = textoLimpio(p.get("descripcion"), "");
                        String imgP = textoLimpio(p.get("imagen"), "img/x1.png");
                %>
                <div class="card-panel grey lighten-5" style="border-radius: 10px;">
                    <input type="hidden" name="id_<%= i %>" value="<%= esc(idP) %>">
                    <input type="hidden" name="modelo_<%= i %>" value="<%= esc(modP) %>">
                    <input type="hidden" name="imgActual_<%= i %>" value="<%= esc(imgP) %>">

                    <div class="row valign-wrapper" style="margin-bottom: 0; flex-wrap: wrap;">
                        <div class="col s12 m2 center-align">
                            <img src="<%= esc(imgP) %>" alt="<%= esc(nomP) %>" class="thumb-img">
                        </div>
                        <div class="col s12 m5">
                            <label>Nombre</label>
                            <input type="text" name="nombre_<%= i %>" value="<%= esc(nomP) %>" required>
                        </div>
                        <div class="col s12 m5">
                            <label>Precio ($)</label>
                            <input type="number" step="0.01" min="0" name="precio_<%= i %>" value="<%= esc(preP) %>" required>
                        </div>
                    </div>
                    <div class="row" style="margin-top: 10px; margin-bottom: 0;">
                        <div class="col s12 m7">
                            <label>Descripción</label>
                            <input type="text" name="desc_<%= i %>" value="<%= esc(descP) %>">
                        </div>
                        <div class="file-field input-field col s12 m5" style="margin-top: 0;">
                            <div class="btn-small grey darken-1">
                                <span>Cambiar img</span>
                                <input type="file" name="imgArchivo_<%= i %>" accept="image/*">
                            </div>
                            <div class="file-path-wrapper">
                                <input class="file-path validate" type="text" placeholder="Nueva imagen (opcional)">
                            </div>
                        </div>
                    </div>
                </div>
                <%
                    }
                %>

                <button type="submit" class="btn waves-effect waves-light teal darken-1">
                    <i class="material-icons left">save</i>Guardar cambios
                </button>
            </form>

            <div style="margin-top: 24px; padding-top: 16px; border-top: 1px solid #e0e0e0;">
                <p style="font-weight: bold; margin-bottom: 10px;">Eliminar del catálogo:</p>
                <div style="display: flex; gap: 10px; flex-wrap: wrap;">
                    <%
                        for (int i = 0; i < productos.size(); i++) {
                            Map p = (Map) productos.get(i);
                            String idProd = textoLimpio(p.get("id"), "");
                            String nomProd = textoLimpio(p.get("nombre"), "Producto " + (i + 1));
                    %>
                    <form action="AdminCatalogoServlet" method="post" style="display: inline;">
                        <input type="hidden" name="accion" value="eliminar">
                        <input type="hidden" name="id" value="<%= esc(idProd) %>">
                        <button type="submit" class="btn-small red darken-2 waves-effect waves-light">
                            <i class="material-icons left">delete</i>Eliminar: <%= esc(nomProd) %>
                        </button>
                    </form>
                    <%
                        }
                    %>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/materialize/1.0.0/js/materialize.min.js"></script>
</body>
</html>