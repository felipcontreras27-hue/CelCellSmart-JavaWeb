package servlet; // Ajusta el paquete al que use tu proyecto en NetBeans

import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "CarritoServlet", urlPatterns = {"/CarritoServlet"})
public class CarritoServlet extends HttpServlet {

    private static double parseDoubleSeguro(String val) {
        if (val == null) {
            return 0.0;
        }
        try {
            return Double.parseDouble(val.trim().replace(",", "."));
        } catch (NumberFormatException e) {
            return 0.0;
        }
    }

    private static int parseIntSeguro(String val, int defecto) {
        if (val == null) {
            return defecto;
        }
        try {
            return Integer.parseInt(val.trim());
        } catch (NumberFormatException e) {
            return defecto;
        }
    }

    private static String textoSeguro(String val, String defecto) {
        if (val == null || val.trim().isEmpty()) {
            return defecto;
        }
        return val.trim();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);

        List carrito = null;
        Object objCarrito = session.getAttribute("carrito");
        if (objCarrito instanceof List) {
            carrito = (List) objCarrito;
        } else {
            carrito = new ArrayList();
            session.setAttribute("carrito", carrito);
        }

        String accion = textoSeguro(request.getParameter("accion"), "agregar");

        if ("vaciar".equalsIgnoreCase(accion)) {
            carrito.clear();
            response.sendRedirect("carrito.jsp?msg=vaciado");
            return;
        }

        if ("restar".equalsIgnoreCase(accion)) {
            int idxRestar = parseIntSeguro(request.getParameter("index"), -1);
            int cantidadQuitar = parseIntSeguro(request.getParameter("cantidadQuitar"), 1);
            if (cantidadQuitar < 1) {
                cantidadQuitar = 1;
            }

            if (idxRestar >= 0 && idxRestar < carrito.size()) {
                Object itemObj = carrito.get(idxRestar);
                if (itemObj instanceof Map) {
                    Map item = (Map) itemObj;
                    int cantActual = parseIntSeguro(String.valueOf(item.get("cantidad")), 1);
                    int nuevaCant = cantActual - cantidadQuitar;

                    if (nuevaCant <= 0) {
                        carrito.remove(idxRestar);
                        response.sendRedirect("carrito.jsp?msg=eliminado");
                        return;
                    } else {
                        item.put("cantidad", nuevaCant);
                        response.sendRedirect("carrito.jsp?msg=actualizado");
                        return;
                    }
                }
            }
            response.sendRedirect("carrito.jsp");
            return;
        }

        if ("eliminar".equalsIgnoreCase(accion)) {
            int idxEliminar = parseIntSeguro(request.getParameter("index"), -1);
            if (idxEliminar >= 0 && idxEliminar < carrito.size()) {
                carrito.remove(idxEliminar);
            }
            response.sendRedirect("carrito.jsp?msg=eliminado");
            return;
        }

        // ---- Accion: agregar ----
        String id = textoSeguro(request.getParameter("id"), "0");
        String nombre = textoSeguro(request.getParameter("nombre"), "Producto");
        String modelo = textoSeguro(request.getParameter("modelo"), nombre);
        double precio = parseDoubleSeguro(request.getParameter("precio"));
        int cantidad = parseIntSeguro(request.getParameter("cantidad"), 1);
        if (cantidad < 1) {
            cantidad = 1;
        }
        if (cantidad > 99) {
            cantidad = 99;
        }

        boolean encontrado = false;
        for (int i = 0; i < carrito.size(); i++) {
            Object itemObj = carrito.get(i);
            if (itemObj instanceof Map) {
                Map item = (Map) itemObj;
                String idExistente = item.get("id") != null ? item.get("id").toString() : "";
                String modeloExistente = item.get("modelo") != null ? item.get("modelo").toString() : "";

                boolean mismoProducto = (!"0".equals(id) && id.equals(idExistente))
                        || nombre.equalsIgnoreCase(String.valueOf(item.get("nombre")));

                if (mismoProducto) {
                    int cantActual = 0;
                    Object cantObj = item.get("cantidad");
                    if (cantObj instanceof Number) {
                        cantActual = ((Number) cantObj).intValue();
                    } else if (cantObj != null) {
                        cantActual = parseIntSeguro(cantObj.toString(), 0);
                    }
                    item.put("cantidad", cantActual + cantidad);
                    if (modeloExistente.trim().isEmpty() || "null".equalsIgnoreCase(modeloExistente)) {
                        item.put("modelo", modelo);
                    }
                    if (precio > 0) {
                        item.put("precio", precio);
                    }
                    encontrado = true;
                    break;
                }
            }
        }

        if (!encontrado) {
            Map nuevoItem = new LinkedHashMap();
            nuevoItem.put("id", id);
            nuevoItem.put("nombre", nombre);
            nuevoItem.put("modelo", modelo);
            nuevoItem.put("precio", precio);
            nuevoItem.put("cantidad", cantidad);
            carrito.add(nuevoItem);
        }

        response.sendRedirect("catalogo.jsp?msg=agregado");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("carrito.jsp");
    }
}