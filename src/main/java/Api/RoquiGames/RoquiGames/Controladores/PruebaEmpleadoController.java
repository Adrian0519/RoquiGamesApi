package Api.RoquiGames.RoquiGames.Controladores;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class PruebaEmpleadoController {

    @GetMapping("api/tienda/prueba")
    public String pruebaEmpleado() {

        return "Empleado identificado";

    }
}
