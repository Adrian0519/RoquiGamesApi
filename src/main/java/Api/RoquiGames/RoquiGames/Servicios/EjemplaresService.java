package Api.RoquiGames.RoquiGames.Servicios;

import Api.RoquiGames.RoquiGames.DTO.CrearEjemplarDTO;
import Api.RoquiGames.RoquiGames.Entidades.Ejemplares;
import Api.RoquiGames.RoquiGames.Entidades.Numerados.EstadoEjemplar;
import Api.RoquiGames.RoquiGames.Entidades.Videojuegos;
import Api.RoquiGames.RoquiGames.Excepciones.PeticionInvalidaException;
import Api.RoquiGames.RoquiGames.Excepciones.RecursoDuplicadoException;
import Api.RoquiGames.RoquiGames.Excepciones.RecursoNoEncontradoException;
import Api.RoquiGames.RoquiGames.Repositorios.EjemplaresRepository;
import Api.RoquiGames.RoquiGames.Repositorios.VideojuegosRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class EjemplaresService {
    private final EjemplaresRepository ejemplaresRepository;
    private final VideojuegosRepository videojuegosRepository;

    public EjemplaresService(EjemplaresRepository ejemplaresRepository, VideojuegosRepository videojuegosRepository) {
        this.ejemplaresRepository = ejemplaresRepository;
        this.videojuegosRepository = videojuegosRepository;
    }

    public Ejemplares reservarEjemplar(Videojuegos videojuego, EstadoEjemplar nuevoEstado) {

        Ejemplares ejemplar = ejemplaresRepository.findFirstByVideojuegosAndEstado(videojuego, EstadoEjemplar.DISPONIBLE)
                .orElseThrow(() -> new RecursoDuplicadoException("No quedan ejemplares de " + videojuego.getTitulo()));
        ejemplar.setEstado(nuevoEstado);
        return ejemplaresRepository.save(ejemplar);

    }

    public Ejemplares liberarEjemplar(Ejemplares ejemplar) {

        ejemplar.setEstado(EstadoEjemplar.DISPONIBLE);

        return ejemplaresRepository.save(ejemplar);

    }

    @Transactional
    public void anadirEjemplar(Integer idVideojuego, CrearEjemplarDTO crearEjemplarDTO) {

        Videojuegos videojuego = videojuegosRepository.findById(idVideojuego)
                .orElseThrow(() -> new RecursoNoEncontradoException("El videojuego no existe"));

        if (crearEjemplarDTO.getCodigoEjemplar() == null || crearEjemplarDTO.getCodigoEjemplar().isBlank()) {
            throw new PeticionInvalidaException("El codigo del ejemplar es obligatorio");
        }

        String codigo = crearEjemplarDTO.getCodigoEjemplar().trim();

        if (ejemplaresRepository.findByCodigoEjemplar(codigo).isPresent()) {
            throw new RecursoDuplicadoException("El codigo del ejemplar ya existe");
        }

        Ejemplares ejemplar = new Ejemplares();
        ejemplar.setVideojuegos(videojuego);
        ejemplar.setCodigoEjemplar(codigo);
        ejemplar.setObservaciones(crearEjemplarDTO.getObservaciones());

        ejemplaresRepository.save(ejemplar);
    }
}
