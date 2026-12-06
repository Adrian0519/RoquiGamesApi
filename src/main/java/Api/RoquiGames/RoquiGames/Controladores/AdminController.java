package Api.RoquiGames.RoquiGames.Controladores;

import Api.RoquiGames.RoquiGames.DTO.PerfilUsuarioDTO;
import Api.RoquiGames.RoquiGames.DTO.RegistrarUsuarioDTO;
import Api.RoquiGames.RoquiGames.Servicios.UsuariosService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/admin")
public class AdminController {

    private final UsuariosService usuariosService;

    public AdminController(UsuariosService usuariosService) {
        this.usuariosService = usuariosService;
    }

    @PostMapping("/empleados")
    @ResponseStatus(HttpStatus.CREATED)
    public PerfilUsuarioDTO crearEmpleado(@Valid @RequestBody RegistrarUsuarioDTO registrarUsuarioDTO){
        return usuariosService.crearEmpleado(registrarUsuarioDTO);
    }
}