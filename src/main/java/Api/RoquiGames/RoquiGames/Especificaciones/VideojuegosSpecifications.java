package Api.RoquiGames.RoquiGames.Especificaciones;

import Api.RoquiGames.RoquiGames.Entidades.Videojuegos;
import Api.RoquiGames.RoquiGames.Entidades.VideojuegosGeneros;
import jakarta.persistence.criteria.Join;
import org.springframework.data.jpa.domain.Specification;

import java.math.BigDecimal;
import java.util.List;

public class VideojuegosSpecifications {

    // root es el videojuego y con root.get("campo") se coge un campo suyo
    // cb monta la condición: isTrue, equal, like, mayor o igual...
    public static Specification<Videojuegos> estaActivo() {
        return (root, query, cb) ->
                cb.isTrue(
                        root.get("activo")
                );
    }

    public static Specification<Videojuegos> disponibleParaComprar() {
        return (root, query, cb) ->
                cb.isTrue(
                        root.get("disponible_compra")
                );
    }

    public static Specification<Videojuegos> disponibleParaAlquilar() {
        return (root, query, cb) ->
                cb.isTrue(
                        root.get("disponible_alquiler")
                );
    }

    public static Specification<Videojuegos> plataformaEn(List<String> plataformas) {
        return (root, query, cb) ->
                root.get("plataforma")
                        .get("nombre")
                        .in(plataformas);
    }

    // los géneros están en la tabla intermedia, no en el videojuego,
    // así que hay que hacer el join a mano para llegar a ellos
    // con el join un juego con varios géneros saldría repetido
    public static Specification<Videojuegos> tieneGenero(String genero) {
        return (root, query, cb) -> {
            Join<Videojuegos, VideojuegosGeneros> vg = root.join("videojuegos_generos");
            query.distinct(true);
            return cb.equal(
                    vg.get("generos")
                            .get("nombre"),
                    genero
            );
        };
    }

    public static Specification<Videojuegos> precioCompraDesde(BigDecimal min) {
        return (root, query, cb) ->
                cb.greaterThanOrEqualTo(
                        root.get("precio_compra"),
                        min
                );
    }

    public static Specification<Videojuegos> precioCompraHasta(BigDecimal max) {
        return (root, query, cb) ->
                cb.lessThanOrEqualTo(
                        root.get("precio_compra"),
                        max
                );
    }

    public static Specification<Videojuegos> precioAlquilerDesde(BigDecimal min) {
        return (root, query, cb) ->
                cb.greaterThanOrEqualTo(
                        root.get("precio_alquiler"),
                        min
                );
    }

    public static Specification<Videojuegos> precioAlquilerHasta(BigDecimal max) {
        return (root, query, cb) ->
                cb.lessThanOrEqualTo(
                        root.get("precio_alquiler"),
                        max
                );
    }

    // like con % busca el texto en cualquier parte del título
    // lower pasa los dos a minúsculas para que zelda y Zelda den lo mismo
    public static Specification<Videojuegos> tituloContiene(String texto) {
        return (root, query, cb) ->
                cb.like(
                        cb.lower(root.get("titulo")),
                        "%" + texto.toLowerCase() + "%"
                );
    }
}
