package Api.RoquiGames.RoquiGames.Controladores;

import Api.RoquiGames.RoquiGames.DTO.CrearEjemplarDTO;
import Api.RoquiGames.RoquiGames.DTO.CrearVideojuegoDTO;
import Api.RoquiGames.RoquiGames.DTO.MostrarVideojuegoDTO;
import Api.RoquiGames.RoquiGames.Servicios.EjemplaresService;
import Api.RoquiGames.RoquiGames.Servicios.VideojuegosService;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/tienda/videojuegos")
public class GestionVideojuegosController {

    private final VideojuegosService videojuegosService;
    private final EjemplaresService ejemplaresService;

    public GestionVideojuegosController(VideojuegosService videojuegosService, EjemplaresService ejemplaresService) {
        this.videojuegosService = videojuegosService;
        this.ejemplaresService = ejemplaresService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public MostrarVideojuegoDTO crearVideojuego(@RequestBody CrearVideojuegoDTO crearVideojuegoDTO) {
        return videojuegosService.crearVideojuego(crearVideojuegoDTO);
    }

    @PostMapping(value = "/{id}/imagen", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<Void> subirImagen(@PathVariable Integer id, @RequestParam("imagen") MultipartFile imagen) {
        videojuegosService.subirImagen(id, imagen);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{id}/ejemplares")
    @ResponseStatus(HttpStatus.CREATED)
    public void anadirEjemplar(@PathVariable Integer id, @RequestBody CrearEjemplarDTO crearEjemplarDTO) {
        ejemplaresService.anadirEjemplar(id, crearEjemplarDTO);
    }
}
