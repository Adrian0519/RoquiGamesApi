package Api.RoquiGames.RoquiGames.DTO;


import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RegistrarUsuarioDTO {
    @NotBlank(message = "No es posible dejar el nick vacio")
    private String nick;
    @NotBlank(message = "No es posible dejar el nombre vacio")
    private String nombre;
    private String apellidos;
    @NotBlank(message = "No es posible dejar el email vacio")
    @Email(message = "El email no tiene un formato valido")
    private String email;
    @NotBlank(message = "No es posible dejar la contrasena vacia")
    private String password;
}
