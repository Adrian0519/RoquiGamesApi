package Api.RoquiGames.RoquiGames.Servicios;

import Api.RoquiGames.RoquiGames.Entidades.Usuarios;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.util.Base64;
import java.util.Date;


@Service
public class JwtService {

    @Value("${jwt.secret}")
    private String secret;

    @Value("${jwt.expiration}")
    private long expiration;

    public String generarToken(Usuarios usuarios) {
        // la clave del .env viene en Base64, se decodifica y se pasa a clave para firmar
        SecretKey secretKey = Keys.hmacShaKeyFor(Base64.getDecoder().decode(secret));
        Date fechaActual = new Date();
        Date fechaExpiracion = new Date(fechaActual.getTime() + expiration);
        return Jwts.builder()
                // el id del usuario, así luego se sabe quién hace cada petición
                .subject(usuarios.getId_usuario().toString())
                // cuándo se creó
                .issuedAt(fechaActual)
                // cuándo caduca (24 h)
                .expiration(fechaExpiracion)
                // se firma para que no se pueda modificar
                .signWith(secretKey)
                // lo deja en el texto que se manda a la app
                .compact();
    }

    public Integer extraerUsuarioId(String token){
        SecretKey secretKey = Keys.hmacShaKeyFor(Base64.getDecoder().decode(secret));

        String idUsuario= Jwts.parser()
                .verifyWith(secretKey)
                .build()
                .parseSignedClaims(token)
                .getPayload()
                .getSubject();
        return Integer.valueOf(idUsuario);
    }
}
