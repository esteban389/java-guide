import { defineCollection, z } from "astro:content";
import { glob } from "astro/loaders";

const docs = defineCollection({
  loader: glob({ pattern: "**/*.{md,mdx}", base: "./src/content/docs" }),
  schema: z.object({
    title: z.string(),
    /** One line under the chapter on its section index. */
    description: z.string().optional(),
    /** Sort key inside the section. Lower comes first. */
    order: z.number().default(999),
    /** Section name shown in the sidebar. */
    section: z.string(),
    /** Optional sub-group inside a section. */
    group: z.string().optional(),
    /** Pages on other sites to read while a chapter is not written. Remove
        this field when you write the chapter. */
    readElsewhere: z
      .array(
        z.object({
          title: z.string(),
          url: z.string().url(),
          site: z.string(),
          covers: z.string(),
        }),
      )
      .optional(),
  }),
});

export const collections = { docs };
