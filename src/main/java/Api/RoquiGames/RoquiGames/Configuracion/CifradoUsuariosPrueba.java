package Api.RoquiGames.RoquiGames.Configuracion;

import Api.RoquiGames.RoquiGames.Entidades.Usuarios;
import Api.RoquiGames.RoquiGames.Repositorios.UsuariosRepository;
import Api.RoquiGames.RoquiGames.Servicios.CifradoService;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Component
public class CifradoUsuariosPrueba implements CommandLineRunner {

    private final UsuariosRepository usuariosRepository;
    private final CifradoService cifradoService;

    public CifradoUsuariosPrueba(UsuariosRepository usuariosRepository, CifradoService cifradoService) {
        this.usuariosRepository = usuariosRepository;
        this.cifradoService = cifradoService;
    }

    @Override
    @Transactional
    public void run(String... args) {

        List<Usuarios> pendientes = usuariosRepository.findByEmailHashStartingWith("PENDIENTE");

        for (Usuarios usuario : pendientes) {
            String email = usuario.getEmail();

            usuario.setEmailHash(cifradoService.generarHashEmail(email));
            usuario.setEmail(cifradoService.cifrar(cifradoService.normalizarEmail(email)));
            usuario.setNombre(cifradoService.cifrar(usuario.getNombre()));

            if (usuario.getApellidos() != null && !usuario.getApellidos().isBlank()) {
                usuario.setApellidos(cifradoService.cifrar(usuario.getApellidos()));
            }

            usuariosRepository.save(usuario);
        }
    }
}