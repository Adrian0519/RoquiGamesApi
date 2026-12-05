package Api.RoquiGames.RoquiGames.Controladores;

import Api.RoquiGames.RoquiGames.DTO.MostrarVideojuegoDTO;
import Api.RoquiGames.RoquiGames.Entidades.Generos;
import Api.RoquiGames.RoquiGames.Entidades.Plataformas;
import Api.RoquiGames.RoquiGames.Servicios.VideojuegosService;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api/videojuegos")
public class VideojuegosController {

    private final VideojuegosService videojuegosService;

    public VideojuegosController(VideojuegosService videojuegosService) {
        this.videojuegosService = videojuegosService;
    }

    @GetMapping("/{id}")
    public MostrarVideojuegoDTO mostrarVideojuego(@PathVariable Integer id) {
        return videojuegosService.obtenerVideojuego(id);
    }

    @GetMapping
    public List<MostrarVideojuegoDTO> listarVideojuegos(@RequestParam(required = false) String titulo,
                                                        @RequestParam(required = false) List<String> plataforma,
                                                        @RequestParam(required = false) List<String> genero,
                                                        @RequestParam(required = false) String modalidad,
                                                        @RequestParam(required = false) BigDecimal precioMin,
                                                        @RequestParam(required = false) BigDecimal precioMax) {
        return videojuegosService.listarVideojuegos(titulo, plataforma, genero, modalidad, precioMin, precioMax);
    }

    @GetMapping("/plataformas")
    public List<String> listarPlataformas() {
        return videojuegosService.listarPlataformas();
    }

    @GetMapping("/generos")
    public List<String> listarGeneros() {
        return videojuegosService.listarGeneros();
    }

    @PostMapping(value = "/{id}/imagen", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<Void> subirImagen(@PathVariable Integer id, @RequestParam("imagen") MultipartFile imagen) {
        videojuegosService.subirImagen(id, imagen);
        return ResponseEntity.noContent().build();
    }

}
