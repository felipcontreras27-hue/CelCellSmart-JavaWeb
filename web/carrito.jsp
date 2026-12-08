<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.net.URLEncoder,java.util.ArrayList,java.util.List,java.util.Locale,java.util.Map"%>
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

    private static String textoLimpio(Object valor, String defecto) {
        if (valor == null) {
            return defecto;
        }
        String s = valor.toString().trim();
        if (s.isEmpty() || "null".equalsIgnoreCase(s)) {
            return defecto;
        }
        return s;
    }
%>
<%
    // ---- Datos de contacto y pago de la tienda (reemplaza por tu numero real) ----
    String numeroNequi = "3000000000";
    String numeroWhatsapp = "573000000000"; // Con indicativo de pais (57 para Colombia) sin '+'
    String numeroWhatsappVisible = "+57 300 000 0000";

    List items = new ArrayList();
    Object carritoObj = session.getAttribute("carrito");
    if (carritoObj instanceof List) {
        List raw = (List) carritoObj;
        for (int i = 0; i < raw.size(); i++) {
            if (raw.get(i) instanceof Map) {
                items.add(raw.get(i));
            }
        }
    }

    int totalUnidades = 0;
    double totalPedido = 0.0;
    StringBuilder resumenWhatsapp = new StringBuilder();
    resumenWhatsapp.append("Hola Cel Cell Smart, quiero consultar/coordinar este pedido:\n");

    for (int i = 0; i < items.size(); i++) {
        Map it = (Map) items.get(i);
        String nom = textoLimpio(it.get("nombre"), "Producto");
        String mod = textoLimpio(it.get("modelo"), nom);
        double pr = aDouble(it.get("precio"));
        int cant = aInt(it.get("cantidad"));
        if (cant < 1) {
            cant = 1;
        }
        double sub = pr * cant;
        totalUnidades += cant;
        totalPedido += sub;

        resumenWhatsapp.append("- ").append(cant).append("x ")
                       .append(nom).append(" (Modelo: ").append(mod).append(") - $")
                       .append(String.format(Locale.US, "%.2f", sub)).append("\n");
    }

    resumenWhatsapp.append("Total estimado: $").append(String.format(Locale.US, "%.2f", totalPedido));

    String urlWhatsapp = "https://wa.me/" + numeroWhatsapp + "?text=";
    try {
        urlWhatsapp += URLEncoder.encode(resumenWhatsapp.toString(), "UTF-8");
    } catch (Exception e) {
        urlWhatsapp = "https://wa.me/" + numeroWhatsapp;
    }

    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Carrito y Coordinacion - Cel Cell Smart</title>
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
            margin: 32px auto;
            padding: 0 20px;
        }
        h1 {
            color: #264694;
            margin-top: 0;
        }
        .box {
            background: #fff;
            border-radius: 14px;
            padding: 24px;
            box-shadow: 0 10px 28px rgba(0, 0, 0, 0.08);
            margin-bottom: 22px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th, td {
            padding: 12px 10px;
            border-bottom: 1px solid #e5e7eb;
            text-align: left;
            font-size: 14px;
        }
        th {
            color: #264694;
            background: #f8fafc;
        }
        .acciones-celda {
            display: flex;
            gap: 6px;
            align-items: center;
            flex-wrap: wrap;
        }
        .input-quitar {
            width: 52px;
            padding: 5px 6px;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            font-size: 12px;
        }
        .btn-restar {
            padding: 6px 10px;
            border: 1px solid #93c5fd;
            background: #eff6ff;
            color: #1d4ed8;
            border-radius: 6px;
            cursor: pointer;
            font-weight: bold;
            font-size: 12px;
        }
        .btn-eliminar {
            padding: 6px 10px;
            border: none;
            background: #fee2e2;
            color: #991b1b;
            border-radius: 6px;
            cursor: pointer;
            font-weight: bold;
            font-size: 12px;
        }
        .total-fila {
            margin-top: 16px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }
        .total-monto {
            font-size: 22px;
            font-weight: bold;
            color: #264694;
        }
        .metodos-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 18px;
            margin-top: 12px;
        }
        .metodo-card {
            border: 1px solid #dbeafe;
            background: #f8fafc;
            border-radius: 12px;
            padding: 18px;
        }
        .metodo-card h3 {
            margin: 0 0 8px 0;
            color: #264694;
            font-size: 17px;
        }
        .metodo-card p {
            margin: 0 0 8px 0;
            font-size: 14px;
            color: #374151;
            line-height: 1.45;
        }
        .badge-ciudad {
            display: inline-block;
            background: #e0f2fe;
            color: #0369a1;
            font-weight: bold;
            font-size: 12px;
            padding: 4px 10px;
            border-radius: 999px;
            margin-top: 4px;
        }
        .btn-wa {
            display: inline-block;
            margin-top: 10px;
            padding: 11px 16px;
            background: #16a34a;
            color: #fff;
            text-decoration: none;
            border-radius: 8px;
            font-weight: bold;
            font-size: 14px;
        }
        .btn-secundario {
            padding: 9px 14px;
            border: 1px solid #cbd5e1;
            background: #fff;
            color: #1f2937;
            border-radius: 8px;
            cursor: pointer;
            font-weight: bold;
            font-size: 13px;
        }
        .aviso {
            background: #eff6ff;
            color: #1e40af;
            padding: 10px 14px;
            border-radius: 8px;
            margin-bottom: 16px;
            font-size: 14px;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <div><strong>Cel Cell Smart</strong></div>
        <div>
            <a href="index.jsp">Inicio</a>
            <a href="catalogo.jsp">Catalogo</a>
            <a href="carrito.jsp">Carrito (<%= totalUnidades %>)</a>
        </div>
    </div>

    <div class="container">
        <h1>Tu Seleccion de Productos</h1>

        <% if ("actualizado".equalsIgnoreCase(msg)) { %>
            <div class="aviso">Cantidad actualizada correctamente.</div>
        <% } else if ("eliminado".equalsIgnoreCase(msg)) { %>
            <div class="aviso">Producto eliminado de la seleccion.</div>
        <% } else if ("vaciado".equalsIgnoreCase(msg)) { %>
            <div class="aviso">Seleccion vaciada.</div>
        <% } %>

        <div class="box">
            <% if (items.isEmpty()) { %>
                <p>Aun no has agregado productos. Ve al <a href="catalogo.jsp">catalogo</a> para elegir equipos o accesorios.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Producto</th>
                            <th>Modelo</th>
                            <th>Precio</th>
                            <th>Cantidad</th>
                            <th>Subtotal</th>
                            <th>Accion</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            for (int i = 0; i < items.size(); i++) {
                                Map it = (Map) items.get(i);
                                String nomIt = textoLimpio(it.get("nombre"), "Producto");
                                String modIt = textoLimpio(it.get("modelo"), nomIt);
                                double prIt = aDouble(it.get("precio"));
                                int cantIt = aInt(it.get("cantidad"));
                                if (cantIt < 1) {
                                    cantIt = 1;
                                }
                                double subIt = prIt * cantIt;
                        %>
                        <tr>
                            <td><strong><%= esc(nomIt) %></strong></td>
                            <td><%= esc(modIt) %></td>
                            <td>$<%= String.format(Locale.US, "%.2f", prIt) %></td>
                            <td><%= cantIt %></td>
                            <td><strong>$<%= String.format(Locale.US, "%.2f", subIt) %></strong></td>
                            <td>
                                <div class="acciones-celda">
                                    <form action="CarritoServlet" method="post" style="display:inline-flex; gap:4px; align-items:center;">
                                        <input type="hidden" name="accion" value="restar">
                                        <input type="hidden" name="index" value="<%= i %>">
                                        <input type="number" name="cantidadQuitar" value="1" min="1" max="<%= cantIt %>" class="input-quitar" required>
                                        <button type="submit" class="btn-restar">Quitar cant.</button>
                                    </form>
                                    <form action="CarritoServlet" method="post" style="display:inline;">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="index" value="<%= i %>">
                                        <button type="submit" class="btn-eliminar">Quitar todo</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%
                            }
                        %>
                    </tbody>
                </table>

                <div class="total-fila">
                    <form action="CarritoServlet" method="post">
                        <input type="hidden" name="accion" value="vaciar">
                        <button type="submit" class="btn-secundario">Vaciar seleccion</button>
                    </form>
                    <div class="total-monto">Total estimado: $<%= String.format(Locale.US, "%.2f", totalPedido) %></div>
                </div>
            <% } %>
        </div>

        <div class="box">
            <h1>Opciones de Pago y Coordinacion de Entrega</h1>
            <p>Este catalogo es informativo y promocional para organizar tu pedido directamente con nosotros sin ingresar datos sensibles en la web.</p>

            <div class="metodos-grid">
                <div class="metodo-card">
                    <h3>Pago Contra Entrega</h3>
                    <p>Pagas en efectivo o al recibir el producto segun disponibilidad de cobertura.</p>
                    <span class="badge-ciudad">Disponible en Villavicencio y Bogota</span>
                </div>

                <div class="metodo-card">
                    <h3>Pago por Nequi</h3>
                    <p>Realiza tu transferencia directamente a nuestra cuenta Nequi:</p>
                    <p><strong>Numero Nequi:</strong> <%= esc(numeroNequi) %></p>
                </div>

                <div class="metodo-card">
                    <h3>Coordinar por WhatsApp</h3>
                    <p>Escribenos para confirmar disponibilidad, pago contra entrega o comprobante Nequi y acordar la entrega:</p>
                    <p><strong>WhatsApp:</strong> <%= esc(numeroWhatsappVisible) %></p>
                    <a class="btn-wa" href="<%= esc(urlWhatsapp) %>" target="_blank" rel="noopener">Escribir por WhatsApp</a>
                </div>
            </div>
        </div>
    </div>
</body>
</html>