package text;

import java.util.Arrays;
import java.util.Locale;
import java.util.stream.Collectors;

public final class Text {
    private Text() {
    }

    public static String capitalize(String word) {
        if (word.isEmpty()) {
            return word;
        }
        return word.substring(0, 1).toUpperCase(Locale.ROOT) + word.substring(1);
    }

    // New in version 2.0.
    public static String capitalizeWords(String sentence) {
        return Arrays.stream(sentence.split(" "))
                .map(Text::capitalize)
                .collect(Collectors.joining(" "));
    }
}
