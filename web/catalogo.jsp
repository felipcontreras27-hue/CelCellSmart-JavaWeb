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
                return Double.parseDouble(valor.toString().trim());
            } catch (NumberFormatException e) {
                return 0.0;
            }
        }
        return 0.0;
    }

    private static int aInt(Object valor) {
        if (valor instanceof Number) {
            return ((Number) valor).intValue();
        }
        if (valor != null) {
            try {
                return Integer.parseInt(valor.toString().trim());
            } catch (NumberFormatException e) {
                return 0;
            }
        }
        return 0;
    }

    private static String fallbackImagenDataUri() {
        String svg = "<svg xmlns='http://www.w3.org/2000/svg' width='400' height='240' viewBox='0 0 400 240'>"
                   + "<rect width='400' height='240' fill='#eef2ff'/>"
                   + "<rect x='155' y='34' width='90' height='152' rx='14' fill='#ffffff' stroke='#2b4c9b' stroke-width='4'/>"
                   + "<circle cx='200' cy='170' r='5' fill='#2b4c9b'/>"
                   + "<text x='200' y='215' font-family='Arial,sans-serif' font-size='14' font-weight='bold' fill='#264694' text-anchor='middle'>Cel Cell Smart</text>"
                   + "</svg>";
        return "data:image/svg+xml;charset=UTF-8," + esc(svg);
    }
%>
<%
    List productos = AdminCatalogoServlet.obtenerProductosBD();
    if (productos.isEmpty()) {
        Object attrProductos = request.getAttribute("productos");
        if (attrProductos == null) {
            attrProductos = session.getAttribute("productosCatalogo");
        }
        if (attrProductos instanceof List) {
            List listaRaw = (List) attrProductos;
            for (int i = 0; i < listaRaw.size(); i++) {
                Object item = listaRaw.get(i);
                if (item instanceof Map) {
                    productos.add(item);
                }
            }
        }
    }
    if (productos.isEmpty()) {
        productos = AdminCatalogoServlet.catalogoBase();
    }

    int totalCarrito = 0;
    Object carritoObj = session.getAttribute("carrito");
    if (carritoObj instanceof List) {
        List carrito = (List) carritoObj;
        for (int i = 0; i < carrito.size(); i++) {
            Object elem = carrito.get(i);
            if (elem instanceof Map) {
                totalCarrito += aInt(((Map) elem).get("cantidad"));
            }
        }
    }

    String mensajeCatalogo = request.getParameter("msg");
    String imagenFallback = fallbackImagenDataUri();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Catalogo - Cel Cell Smart</title>
    <style>
        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #f4f6fb;
            color: #1f2937;
        }
        .navbar {
            background: #2b4c9b;
            color: #fff;
            padding: 16px 32px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .navbar a {
            color: #fff;
            text-decoration: none;
            font-weight: bold;
            margin-left: 18px;
        }
        .container {
            max-width: 960px;
            margin: 36px auto;
            padding: 0 20px;
        }
        h1 {
            text-align: center;
            color: #264694;
            margin-top: 0;
            margin-bottom: 24px;
        }
        .alerta {
            background: #dcfce7;
            color: #166534;
            text-align: center;
            padding: 12px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-size: 14px;
            font-weight: bold;
        }
        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 22px;
        }
        .card {
            background: #fff;
            border-radius: 14px;
            padding: 20px 24px 24px;
            box-shadow: 0 10px 28px rgba(0, 0, 0, 0.08);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .img-box {
            width: 100%;
            height: 175px;
            background: #f8fafc;
            border-radius: 10px;
            overflow: hidden;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 14px;
        }
        .img-box img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }
        .modelo-tag {
            font-size: 12px;
            font-weight: bold;
            color: #17a2b8;
            text-transform: uppercase;
            margin-bottom: 6px;
        }
        .card h2 {
            margin: 0 0 10px 0;
            font-size: 19px;
            color: #111827;
        }
        .card p {
            margin: 0 0 16px 0;
            font-size: 14px;
            color: #4b5563;
            line-height: 1.45;
        }
        .precio {
            font-size: 20px;
            font-weight: bold;
            color: #264694;
            margin-bottom: 14px;
        }
        .fila-form {
            display: flex;
            gap: 10px;
            align-items: center;
        }
        .input-cant {
            width: 68px;
            padding: 9px;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            font-size: 14px;
        }
        .btn-agregar {
            flex: 1;
            padding: 11px 14px;
            border: none;
            border-radius: 8px;
            color: #fff;
            font-weight: bold;
            font-size: 13px;
            cursor: pointer;
            background: linear-gradient(90deg, #17a2b8 0%, #3b5998 100%);
        }
    </style>
</head>
<body>
    <div class="navbar">
        <div><strong>Cel Cell Smart</strong></div>
        <div>
            <a href="index.jsp">Inicio</a>
            <a href="carrito.jsp">Carrito (<%= totalCarrito %>)</a>
        </div>
    </div>

    <div class="container">
        <h1>Catalogo de Celulares y Accesorios</h1>

        <% if ("agregado".equalsIgnoreCase(mensajeCatalogo)) { %>
            <div class="alerta">Producto agregado al carrito correctamente.</div>
        <% } %>

        <div class="grid">
            <%
                for (int i = 0; i < productos.size(); i++) {
                    Map prod = (Map) productos.get(i);

                    String idProd = prod.get("id") != null ? prod.get("id").toString() : String.valueOf(i + 1);
                    String nombreProd = prod.get("nombre") != null ? prod.get("nombre").toString() : "Producto";
                    String modeloProd = prod.get("modelo") != null ? prod.get("modelo").toString() : nombreProd;
                    String descProd = prod.get("descripcion") != null ? prod.get("descripcion").toString() : "";
                    String imgRaw = prod.get("imagen") != null ? prod.get("imagen").toString().trim() : "";
                    String imgSrc = imgRaw.isEmpty() ? imagenFallback : imgRaw;
                    String precioTexto = String.format(Locale.US, "%.2f", aDouble(prod.get("precio")));
            %>
            <div class="card">
                <div>
                    <div class="img-box">
                        <img src="<%= esc(imgSrc) %>"
                             alt="<%= esc(nombreProd) %>"
                             onerror="this.onerror=null;this.src='<%= esc(imagenFallback) %>';">
                    </div>
                    <div class="modelo-tag">Modelo: <%= esc(modeloProd) %></div>
                    <h2><%= esc(nombreProd) %></h2>
                    <% if (!descProd.trim().isEmpty()) { %>
                        <p><%= esc(descProd) %></p>
                    <% } %>
                </div>

                <div>
                    <div class="precio">$<%= precioTexto %></div>
                    <form action="CarritoServlet" method="post" class="fila-form">
                        <input type="hidden" name="accion" value="agregar">
                        <input type="hidden" name="id" value="<%= esc(idProd) %>">
                        <input type="hidden" name="nombre" value="<%= esc(nombreProd) %>">
                        <input type="hidden" name="modelo" value="<%= esc(modeloProd) %>">
                        <input type="hidden" name="precio" value="<%= precioTexto %>">
                        <input type="number" name="cantidad" value="1" min="1" max="99" class="input-cant" required>
                        <button type="submit" class="btn-agregar">Agregar al Carrito</button>
                    </form>
                </div>
            </div>
            <%
                }
            %>
        </div>
    </div>
</body>
</html>