package Api.RoquiGames.RoquiGames.Repositorios;

import Api.RoquiGames.RoquiGames.Entidades.Generos;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface GenerosRepository extends JpaRepository<Generos, Integer> {

    Optional<Generos> findByNombre(String nombre);

}
