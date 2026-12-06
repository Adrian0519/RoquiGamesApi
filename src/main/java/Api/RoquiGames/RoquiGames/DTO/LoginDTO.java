package Api.RoquiGames.RoquiGames.DTO;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class LoginDTO {
    @NotBlank(message = "No es posible dejar el email vacio")
    private String email;
    @NotBlank(message = "No es posible dejar la contrasena vacia")
    private String password;
}
