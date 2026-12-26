/**
 * The one ordering of the guide. The sidebar, the section pages and the
 * previous/next links all read it, so they cannot disagree.
 *
 * A track (see tracks.ts) holds sections (a directory under content/docs).
 * A section holds chapters, with optional sub-groups.
 *
 * Adapted from Zig Guide Live. See NOTICE.md.
 */
import { getCollection, type CollectionEntry } from "astro:content";
import { TRACKS, TRACK_OF } from "./tracks";

export type Doc = CollectionEntry<"docs">;

export interface NavGroup {
  /** Empty for chapters with no `group`. */
  label: string;
  slug: string;
  members: Doc[];
}

export interface NavSection {
  title: string;
  slug: string;
  groups: NavGroup[];
}

export interface NavTrack {
  title: string;
  blurb: string;
  sections: NavSection[];
}

export interface Stop {
  id: string;
  href: string;
  title: string;
  kicker: string;
}

const base = import.meta.env.BASE_URL;

/** Every chapter lives under this path segment. */
export const GUIDE_SLUG = "learn";
export const guideHref = `${base}${GUIDE_SLUG}/`;
export const guideRoute = (id: string) => `${GUIDE_SLUG}/${id}`;
export const pageHref = (id: string) => `${guideHref}${id}/`;

export async function navTracks(): Promise<NavTrack[]> {
  const docs = await getCollection("docs");
  const sections = new Map<string, NavSection>();

  for (const doc of docs.sort((a, b) => a.data.order - b.data.order)) {
    const slug = doc.id.split("/")[0];
    const section = sections.get(slug) ?? { title: doc.data.section, slug, groups: [] };

    const label = doc.data.group ?? "";
    // A new run starts whenever the label changes, so chapters after a
    // sub-group stay after it.
    let group = section.groups.at(-1);
    if (!group || group.label !== label) {
      group = { label, slug: doc.id.split("/").slice(0, -1).join("/"), members: [] };
      section.groups.push(group);
    }
    group.members.push(doc);
    sections.set(slug, section);
  }

  // Fail the build instead of putting a new section in a random place.
  const unplaced = [...sections.keys()].filter((slug) => !TRACK_OF.has(slug));
  if (unplaced.length > 0) {
    throw new Error(`Add these sections to TRACKS in src/tracks.ts: ${unplaced.join(", ")}`);
  }

  return TRACKS.map((track) => ({
    title: track.title,
    blurb: track.blurb,
    sections: track.sections.flatMap((slug) => sections.get(slug) ?? []),
  }));
}

export async function navSections(): Promise<NavSection[]> {
  return (await navTracks()).flatMap((track) => track.sections);
}

/** Every page in the order a reader who selects "next" sees it. */
export function readingOrder(sections: NavSection[]): Stop[] {
  return sections.flatMap((section) => [
    { id: section.slug, href: pageHref(section.slug), title: section.title, kicker: "Section" },
    ...section.groups.flatMap((group) =>
      group.members.map((doc) => ({
        id: doc.id,
        href: pageHref(doc.id),
        title: doc.data.title,
        kicker: group.label || section.title,
      })),
    ),
  ]);
}

export function neighbours(stops: Stop[], id: string): { prev?: Stop; next?: Stop } {
  const at = stops.findIndex((stop) => stop.id === id);
  if (at < 0) return {};
  return { prev: stops[at - 1], next: stops[at + 1] };
}
