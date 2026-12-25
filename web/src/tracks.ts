/**
 * The tracks of the guide and the sections in each, in reading order.
 * A new section needs a row here, or the build fails.
 */
export interface Track {
  title: string;
  /** One line under the heading on the home page. */
  blurb: string;
  /** Section directories under content/docs, in order. */
  sections: string[];
}

export const TRACKS: Track[] = [
  {
    title: "Core path",
    blurb: "The language and the everyday library.",
    sections: ["getting-started", "language-basics", "modelling-with-types", "errors-and-generics", "data-structures", "everyday-library", "concurrency"],
  },
  {
    title: "Building applications",
    blurb: "From the JDK tools to a finished application.",
    sections: ["building-applications"],
  },
  {
    title: "Systems",
    blurb: "The operating system, the terminal, the network and pixels.",
    sections: ["operating-system", "terminal-programming", "networking", "graphics"],
  },
  {
    title: "Going deeper",
    blurb: "The internals of the JVM, and metaprogramming.",
    sections: ["under-the-jvm", "metaprogramming"],
  },
  {
    title: "Cookbook",
    blurb: "Short solutions to common problems.",
    sections: ["cookbook"],
  },
  {
    title: "From scratch",
    blurb: "Build common tools with your own code.",
    sections: ["shell", "unix-tools", "tiny-language", "jvm-compiler", "web-server", "storage", "file-system", "raft", "dns-resolver", "browser", "dependency-injection", "test-framework", "mocking-library", "build-tool", "thread-pool", "json-library", "class-file-reader", "web-framework"],
  },
  {
    title: "Projects",
    blurb: "Larger programs, one at a time.",
    sections: ["redis-server", "orm", "url-shortener", "game", "paint-program", "chat-server", "rest-api", "booking-system", "job-processor", "publishing-a-library", "minecraft-plugin"],
  },
  {
    title: "Practice",
    blurb: "Algorithms and exercises.",
    sections: ["practice"],
  },
  {
    title: "Frameworks",
    blurb: "Spring Boot, after the language.",
    sections: ["spring-boot"],
  },
  {
    title: "Resources",
    blurb: "Official documentation, tutorials and specifications.",
    sections: ["resources"],
  },
];

export const TRACK_OF = new Map(
  TRACKS.flatMap((track) => track.sections.map((slug) => [slug, track.title] as const)),
);

/** The colour of a section in the Arcade palette, from its place in the table. */
const SECTION_ORDER = TRACKS.flatMap((track) => track.sections);
export function sectionHue(slug: string): number | undefined {
  const at = SECTION_ORDER.indexOf(slug);
  return at < 0 ? undefined : at % 8;
}
