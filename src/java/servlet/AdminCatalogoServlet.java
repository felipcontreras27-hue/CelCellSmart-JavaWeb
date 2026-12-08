package servlet;

import cel.cellsmart.conexion.Conexion;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet(name = "AdminCatalogoServlet", urlPatterns = {"/AdminCatalogoServlet"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 15
)
public class AdminCatalogoServlet extends HttpServlet {

    private static boolean esAdmin(HttpSession session) {
        if (session == null) {
            return false;
        }
        Object rol = session.getAttribute("rol");
        if (rol == null) {
            rol = session.getAttribute("perfil");
        }
        return rol != null && "admin".equalsIgnoreCase(rol.toString().trim());
    }

    private static String textoLimpio(String val, String defecto) {
        if (val == null) {
            return defecto;
        }
        String s = val.trim();
        return s.isEmpty() ? defecto : s;
    }

    private static double aDouble(String val) {
        if (val == null) {
            return 0.0;
        }
        try {
            return Double.parseDouble(val.trim().replace(",", "."));
        } catch (NumberFormatException e) {
            return 0.0;
        }
    }

    private static int aInt(String val, int defecto) {
        if (val == null) {
            return defecto;
        }
        try {
            return Integer.parseInt(val.trim());
        } catch (NumberFormatException e) {
            return defecto;
        }
    }

    private static Map crearProducto(String id, String nombre, String modelo,
                                     double precio, String descripcion, String imagen) {
        Map p = new LinkedHashMap();
        p.put("id", id);
        p.put("nombre", nombre);
        p.put("modelo", modelo);
        p.put("precio", precio);
        p.put("descripcion", descripcion);
        p.put("imagen", imagen);
        return p;
    }

    public static List obtenerProductosBD() {
        List lista = new ArrayList();
        String sql = "SELECT id, nombre, descripcion, precio, stock, imagen_url, estado "
                   + "FROM productos ORDER BY id ASC";
        try (Connection con = Conexion.conectar();
             PreparedStatement ps = con != null ? con.prepareStatement(sql) : null;
             ResultSet rs = ps != null ? ps.executeQuery() : null) {
            if (rs != null) {
                while (rs.next()) {
                    String id = String.valueOf(rs.getInt("id"));
                    String nombre = rs.getString("nombre");
                    String desc = rs.getString("descripcion");
                    double precio = rs.getDouble("precio");
                    String img = rs.getString("imagen_url");
                    lista.add(crearProducto(
                            id,
                            nombre != null ? nombre : "Producto",
                            nombre != null ? nombre : "Producto",
                            precio,
                            desc != null ? desc : "",
                            (img != null && !img.trim().isEmpty()) ? img.trim() : "img/x1.png"
                    ));
                }
            }
        } catch (Exception e) {
            System.out.println("Error consultando productos en BD: " + e.getMessage());
        }
        return lista;
    }

    public static List catalogoBase() {
        List desdeBD = obtenerProductosBD();
        if (!desdeBD.isEmpty()) {
            return desdeBD;
        }
        List base = new ArrayList();
        base.add(crearProducto(
                "1", "Smartphone CelCell Smart X1", "X1", 850000.00,
                "Teléfono gama media con 128GB de almacenamiento",
                "img/x1.png"
        ));
        base.add(crearProducto(
                "2", "Cargador Carga Rápida 33W", "33W Fast Charger", 65000.00,
                "Cargador con cable USB Tipo C",
                "img/cargador33w.png"
        ));
        base.add(crearProducto(
                "3", "Audífonos Bluetooth Wireless", "Wireless Earbuds", 120000.00,
                "Cancelación de ruido pasiva y batería de larga duración",
                "img/audifonos.png"
        ));
        return base;
    }

    private String guardarImagen(HttpServletRequest request, Part part, String respaldo) throws IOException {
        if (part == null || part.getSize() <= 0) {
            return respaldo;
        }
        String submitted = part.getSubmittedFileName();
        if (submitted == null || submitted.trim().isEmpty()) {
            return respaldo;
        }
        String fileName = Paths.get(submitted).getFileName().toString();
        String limpio = fileName.replaceAll("[^a-zA-Z0-9._-]", "_");
        String nombreFinal = System.currentTimeMillis() + "_" + limpio;

        String appPath = request.getServletContext().getRealPath("");
        if (appPath == null) {
            return respaldo;
        }

        File carpetaImg = new File(appPath, "img");
        if (!carpetaImg.exists()) {
            carpetaImg.mkdirs();
        }

        Path destino = new File(carpetaImg, nombreFinal).toPath();
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, destino, StandardCopyOption.REPLACE_EXISTING);
        }
        return "img/" + nombreFinal;
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);

        if (!esAdmin(session)) {
            response.sendRedirect("catalogo.jsp?msg=sin_permiso");
            return;
        }

        String accion = textoLimpio(request.getParameter("accion"), "");

        if ("agregar".equalsIgnoreCase(accion)) {
            String nombre = textoLimpio(request.getParameter("nombre"), "");
            double precio = aDouble(request.getParameter("precio"));
            String descripcion = textoLimpio(request.getParameter("descripcion"), "Producto disponible en Cel Cell Smart.");

            if (nombre.isEmpty()) {
                response.sendRedirect("admincatalogo.jsp?msg=error_nombre");
                return;
            }

            Part imagenPart = null;
            try {
                imagenPart = request.getPart("imagenArchivo");
            } catch (Exception e) {
                imagenPart = null;
            }
            String rutaImg = guardarImagen(request, imagenPart, "img/x1.png");

            String sql = "INSERT INTO productos (categoria_id, nombre, descripcion, precio, stock, imagen_url, estado) "
                       + "VALUES (NULL, ?, ?, ?, 10, ?, 'disponible')";
            try (Connection con = Conexion.conectar();
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, nombre);
                ps.setString(2, descripcion);
                ps.setDouble(3, precio);
                ps.setString(4, rutaImg);
                ps.executeUpdate();
            } catch (Exception e) {
                throw new ServletException("Error al insertar producto en cel_cell_smart", e);
            }

            session.setAttribute("productosCatalogo", obtenerProductosBD());
            response.sendRedirect("admincatalogo.jsp?msg=agregado");
            return;
        }

        if ("eliminar".equalsIgnoreCase(accion)) {
            int idProd = aInt(request.getParameter("id"), -1);
            if (idProd > 0) {
                String sql = "DELETE FROM productos WHERE id = ?";
                try (Connection con = Conexion.conectar();
                     PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, idProd);
                    ps.executeUpdate();
                } catch (Exception e) {
                    throw new ServletException("Error al eliminar producto en cel_cell_smart", e);
                }
            }
            session.setAttribute("productosCatalogo", obtenerProductosBD());
            response.sendRedirect("admincatalogo.jsp?msg=eliminado");
            return;
        }

        if ("guardar_todo".equalsIgnoreCase(accion)) {
            int total = aInt(request.getParameter("totalItems"), 0);
            String sql = "UPDATE productos SET nombre = ?, descripcion = ?, precio = ?, imagen_url = ? WHERE id = ?";

            try (Connection con = Conexion.conectar();
                 PreparedStatement ps = con.prepareStatement(sql)) {
                for (int i = 0; i < total; i++) {
                    int idVal = aInt(request.getParameter("id_" + i), -1);
                    String nomVal = textoLimpio(request.getParameter("nombre_" + i), "");
                    double preVal = aDouble(request.getParameter("precio_" + i));
                    String descVal = textoLimpio(request.getParameter("desc_" + i), "");
                    String imgActual = textoLimpio(request.getParameter("imgActual_" + i), "img/x1.png");

                    Part parteEdit = null;
                    try {
                        parteEdit = request.getPart("imgArchivo_" + i);
                    } catch (Exception e) {
                        parteEdit = null;
                    }
                    String imgFinal = guardarImagen(request, parteEdit, imgActual);

                    if (idVal > 0 && !nomVal.isEmpty()) {
                        ps.setString(1, nomVal);
                        ps.setString(2, descVal);
                        ps.setDouble(3, preVal);
                        ps.setString(4, imgFinal);
                        ps.setInt(5, idVal);
                        ps.addBatch();
                    }
                }
                ps.executeBatch();
            } catch (Exception e) {
                throw new ServletException("Error al actualizar productos en cel_cell_smart", e);
            }

            session.setAttribute("productosCatalogo", obtenerProductosBD());
            response.sendRedirect("admincatalogo.jsp?msg=guardado");
            return;
        }

        response.sendRedirect("admincatalogo.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("admincatalogo.jsp");
    }
}