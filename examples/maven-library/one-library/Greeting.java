package guide.text;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;

import org.apache.commons.lang3.StringUtils;

public class Greeting {
    public static String forName(String name) {
        return template().formatted(StringUtils.capitalize(name));
    }

    private static String template() {
        // With no slash at the start, the path is relative to this package.
        try (InputStream in = Greeting.class.getResourceAsStream("greeting.txt")) {
            if (in == null) {
                throw new IllegalStateException("greeting.txt is not on the class path");
            }
            return new String(in.readAllBytes(), StandardCharsets.UTF_8).strip();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }
}
