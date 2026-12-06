package Api.RoquiGames.RoquiGames.Repositorios;

import Api.RoquiGames.RoquiGames.Entidades.Ejemplares;
import Api.RoquiGames.RoquiGames.Entidades.Numerados.EstadoEjemplar;
import Api.RoquiGames.RoquiGames.Entidades.Videojuegos;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface EjemplaresRepository extends JpaRepository<Ejemplares, Integer> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<Ejemplares> findFirstByVideojuegosAndEstado(Videojuegos videojuegos, EstadoEjemplar estado);

    long countByVideojuegosAndEstado(Videojuegos videojuegos, EstadoEjemplar estado);

    @Query("SELECT COUNT(e) > 0 FROM Ejemplares e WHERE e.codigo_ejemplar = :codigo")
    boolean existeCodigo(@Param("codigo") String codigo);

}
