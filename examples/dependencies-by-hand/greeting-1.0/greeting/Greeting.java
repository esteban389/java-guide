package greeting;

import text.Text;

public final class Greeting {
    private Greeting() {
    }

    public static String forName(String name) {
        // capitalizeWords exists in text 2.0, but not in text 1.0.
        return "Hello, " + Text.capitalizeWords(name) + ".";
    }
}
