package text;

import java.util.Locale;

public final class Text {
    private Text() {
    }

    public static String capitalize(String word) {
        if (word.isEmpty()) {
            return word;
        }
        return word.substring(0, 1).toUpperCase(Locale.ROOT) + word.substring(1);
    }
}
