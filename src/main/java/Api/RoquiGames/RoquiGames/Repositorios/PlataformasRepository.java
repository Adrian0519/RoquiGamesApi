package Api.RoquiGames.RoquiGames.Repositorios;

import Api.RoquiGames.RoquiGames.Entidades.Plataformas;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface PlataformasRepository extends JpaRepository<Plataformas, Integer> {

    Optional<Plataformas> findByNombre(String nombre);

}
