package Api.RoquiGames.RoquiGames.Servicios;

import Api.RoquiGames.RoquiGames.DTO.CrearVideojuegoDTO;
import Api.RoquiGames.RoquiGames.DTO.MostrarVideojuegoDTO;
import Api.RoquiGames.RoquiGames.Entidades.*;
import Api.RoquiGames.RoquiGames.Entidades.Numerados.EstadoEjemplar;
import Api.RoquiGames.RoquiGames.Especificaciones.VideojuegosSpecifications;
import Api.RoquiGames.RoquiGames.Excepciones.PeticionInvalidaException;
import Api.RoquiGames.RoquiGames.Excepciones.RecursoDuplicadoException;
import Api.RoquiGames.RoquiGames.Excepciones.RecursoNoEncontradoException;
import Api.RoquiGames.RoquiGames.Repositorios.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.List;

@Service
public class VideojuegosService {

    private VideojuegosRepository videojuegosRepository;
    private PlataformasRepository plataformasRepository;
    private GenerosRepository generosRepository;
    private VideojuegosGenerosRepository videojuegosGenerosRepository;
    private EjemplaresRepository ejemplaresRepository;
    @Value("${roqui.imagenes.ruta}")
    private String carpetaImagenes;
    private static final List<String> TIPOS = List.of("image/jpeg", "image/png");
    private static final long TAMANIO_MAXIMO = 2 * 1024 * 1024;

    public VideojuegosService(VideojuegosRepository videojuegosRepository, PlataformasRepository plataformasRepository, GenerosRepository generosRepository, VideojuegosGenerosRepository videojuegosGenerosRepository, EjemplaresRepository ejemplaresRepository) {
        this.videojuegosRepository = videojuegosRepository;
        this.plataformasRepository = plataformasRepository;
        this.generosRepository = generosRepository;
        this.videojuegosGenerosRepository = videojuegosGenerosRepository;
        this.ejemplaresRepository = ejemplaresRepository;
    }

    private MostrarVideojuegoDTO convertirADTO(Videojuegos videojuegos) {

        return MostrarVideojuegoDTO.builder()
                .id_videojuego(videojuegos.getId_videojuego())
                .titulo(videojuegos.getTitulo())
                .descripcion(videojuegos.getDescripcion())
                .anio_lanzamiento(videojuegos.getAnio_lanzamiento())
                .plataforma(videojuegos.getPlataforma().getNombre())
                .precio_compra(videojuegos.getPrecio_compra())
                .precio_alquiler(videojuegos.getPrecio_alquiler())
                .disponible_compra(videojuegos.getDisponible_compra())
                .disponible_alquiler(videojuegos.getDisponible_alquiler())
                .generos(videojuegos.getVideojuegos_generos().stream()
                        .map(vg -> vg.getGeneros().getNombre())
                        .toList())
                .imagen(videojuegos.getImagen())
                .existencias((int) ejemplaresRepository.countByVideojuegosAndEstado(videojuegos, EstadoEjemplar.DISPONIBLE))
                .build();

    }

    private Specification<Videojuegos> filtroPrecio(String modalidad, BigDecimal precioMin, BigDecimal precioMax) {

        // Condición vacía (no filtra nada): hace el papel del antiguo where(null),
        // pero sin ser null, así que se le puede encadenar .and() / .or() sin errores.
        // Spring Data JPA 4 ya no admite null como Specification.
        Specification<Videojuegos> compra = Specification.unrestricted();
        if (precioMin != null) {
            compra = compra.and(VideojuegosSpecifications.precioCompraDesde(precioMin));
        }
        if (precioMax != null) {
            compra = compra.and(VideojuegosSpecifications.precioCompraHasta(precioMax));
        }

        Specification<Videojuegos> alquiler = Specification.unrestricted();
        if (precioMin != null) {
            alquiler = alquiler.and(VideojuegosSpecifications.precioAlquilerDesde(precioMin));
        }
        if (precioMax != null) {
            alquiler = alquiler.and(VideojuegosSpecifications.precioAlquilerHasta(precioMax));
        }

        if ("compra".equals(modalidad)) {

            return compra;

        } else if ("alquiler".equals(modalidad)) {

            return alquiler;

        } else {

            return compra.or(alquiler);

        }
    }

    public MostrarVideojuegoDTO obtenerVideojuego(Integer idVideojuego) {

        Videojuegos videojuego = videojuegosRepository.findById(idVideojuego)
                .orElseThrow(() -> new RecursoNoEncontradoException("El videojuego no existe"));

        if (!videojuego.getActivo()) {
            throw new RecursoNoEncontradoException("El videojuego no existe");
        }

        return convertirADTO(videojuego);

    }

    @Transactional
    public MostrarVideojuegoDTO  crearVideojuego(CrearVideojuegoDTO crearVideojuegoDTO) {

        if (crearVideojuegoDTO.getTitulo()==null || crearVideojuegoDTO.getPlataforma()==null || crearVideojuegoDTO.getCodigoProducto()==null || crearVideojuegoDTO.getGeneros() == null || crearVideojuegoDTO.getGeneros().isEmpty()){

            throw new PeticionInvalidaException("El titulo , la plataforma y el codigo de producto son obligatorios ");

        }

        if (Boolean.TRUE.equals(crearVideojuegoDTO.getDisponibleAlquiler()) && crearVideojuegoDTO.getPrecioAlquiler() == null) {

            throw new PeticionInvalidaException("No puedes poner un juego a alquilar sin precio");

        }

        if (Boolean.TRUE.equals(crearVideojuegoDTO.getDisponibleCompra()) && crearVideojuegoDTO.getPrecioCompra() == null) {

            throw new PeticionInvalidaException("No puedes poner un juego a vender sin precio");

        }

        if (videojuegosRepository.findByCodigoProducto(crearVideojuegoDTO.getCodigoProducto()).isPresent()) {
            throw new RecursoDuplicadoException("El codigo del producto esta duplicado");
        }

        Plataformas plataforma = plataformasRepository.findByNombre(crearVideojuegoDTO.getPlataforma())
                .orElseThrow(() -> new RecursoNoEncontradoException("La plataforma no existe"));

        Videojuegos videojuego=new Videojuegos();
        videojuego.setCodigoProducto(crearVideojuegoDTO.getCodigoProducto());
        videojuego.setTitulo(crearVideojuegoDTO.getTitulo());
        videojuego.setDescripcion(crearVideojuegoDTO.getDescripcion());
        videojuego.setAnio_lanzamiento(crearVideojuegoDTO.getAnioLanzamiento());
        videojuego.setPlataforma(plataforma);
        videojuego.setPrecio_compra(crearVideojuegoDTO.getPrecioCompra());
        videojuego.setPrecio_alquiler(crearVideojuegoDTO.getPrecioAlquiler());

        if (crearVideojuegoDTO.getDisponibleCompra() != null) {
            videojuego.setDisponible_compra(crearVideojuegoDTO.getDisponibleCompra());
        }

        if (crearVideojuegoDTO.getDisponibleAlquiler() != null) {
            videojuego.setDisponible_alquiler(crearVideojuegoDTO.getDisponibleAlquiler());
        }

        videojuegosRepository.save(videojuego);

        List<VideojuegosGeneros> listaGeneros = new ArrayList<>();

        for (String nombreGenero : crearVideojuegoDTO.getGeneros()) {

            Generos genero = generosRepository.findByNombre(nombreGenero)
                    .orElseThrow(() -> new RecursoNoEncontradoException("El genero " + nombreGenero + " no existe"));

            VideojuegosGeneros videojuegosGeneros = new VideojuegosGeneros();
            videojuegosGeneros.setId(new VideojuegosGenerosId(videojuego.getId_videojuego(), genero.getId_genero()));
            videojuegosGeneros.setVideojuegos(videojuego);
            videojuegosGeneros.setGeneros(genero);

            listaGeneros.add(videojuegosGenerosRepository.save(videojuegosGeneros));

        }

        videojuego.setVideojuegos_generos(listaGeneros);
        return convertirADTO(videojuego);
    }

    public List<MostrarVideojuegoDTO> listarVideojuegos(String titulo, List<String> plataformas, List<String> generos, String modalidad, BigDecimal precioMin, BigDecimal precioMax) {
        Specification<Videojuegos> specificaciones = VideojuegosSpecifications.estaActivo();

        if (titulo != null && !titulo.isBlank()) {
            specificaciones = specificaciones.and(VideojuegosSpecifications.tituloContiene(titulo.trim()));
        }

        if (plataformas != null && !plataformas.isEmpty()) {
            specificaciones = specificaciones.and(VideojuegosSpecifications.plataformaEn(plataformas));
        }

        if (generos != null && !generos.isEmpty()) {
            for (int i = 0; i < generos.size(); i++) {
                specificaciones = specificaciones.and(VideojuegosSpecifications.tieneGenero(generos.get(i)));
            }
        }

        if ("compra".equals(modalidad)) {
            specificaciones = specificaciones.and(VideojuegosSpecifications.disponibleParaComprar());
        } else if ("alquiler".equals(modalidad)) {
            specificaciones = specificaciones.and(VideojuegosSpecifications.disponibleParaAlquilar());
        }

        if (precioMin != null || precioMax != null) {
            specificaciones = specificaciones.and(filtroPrecio(modalidad, precioMin, precioMax));
        }

        List<Videojuegos> juegos = videojuegosRepository.findAll(specificaciones);
        List<MostrarVideojuegoDTO> resultado = new ArrayList<>();

        for (int i = 0; i < juegos.size(); i++) {
            resultado.add(convertirADTO(juegos.get(i)));
        }

        return resultado;
    }

    public List<String> listarPlataformas() {
        return plataformasRepository.findAll().stream()
                .map(Plataformas::getNombre)
                .sorted()
                .toList();
    }

    public List<String> listarGeneros() {
        return generosRepository.findAll().stream()
                .map(Generos::getNombre)
                .sorted()
                .toList();
    }
    @Transactional
    public void subirImagen(Integer idVideojuego, MultipartFile archivo) {
        Videojuegos videojuego = videojuegosRepository.findById(idVideojuego)
                .orElseThrow(() -> new RecursoNoEncontradoException("El videojuego no existe"));

        if (archivo == null || archivo.isEmpty()) {
            throw new PeticionInvalidaException("No se ha enviado ninguna imagen");
        }
        if (!TIPOS.contains(archivo.getContentType())) {
            throw new PeticionInvalidaException("La imagen debe ser JPG o PNG");
        }
        if (archivo.getSize() > TAMANIO_MAXIMO) {
            throw new PeticionInvalidaException("La imagen no puede superar los 2 MB");
        }

        try {
            byte[] bytes = archivo.getBytes();
            if (ImageIO.read(new ByteArrayInputStream(bytes)) == null) {
                throw new PeticionInvalidaException("El archivo no es una imagen valida");
            }

            Path carpeta = Paths.get(carpetaImagenes);
            String extension = archivo.getContentType().equals("image/png") ? ".png" : ".jpg";
            String nombre = videojuego.getCodigoProducto() + extension;

            if (videojuego.getImagen() != null) {
                Files.deleteIfExists(carpeta.resolve(videojuego.getImagen()));
            }
            Files.write(carpeta.resolve(nombre), bytes);

            videojuego.setImagen(nombre);
            videojuegosRepository.save(videojuego);
        } catch (IOException e) {
            throw new RuntimeException("No se pudo guardar la imagen");
        }
    }
}
