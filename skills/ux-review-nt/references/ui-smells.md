## Phase 2c — Generated-interface smells

Web, native and TUI surfaces; on a CLI apply the copy rows only. Generated interfaces repeat a few habits that add things a newcomer must read past. Check the screens and strings already captured in Phase 2.

**A smell is a finding only with a beat and a cost.** Name the screen, quote the string or element, and say what the newcomer loses: time, a wrong belief, a missed action. A matter of taste with no cost gets one line in the report under `Style notes`, unranked. Never propose a replacement visual style.

**Copy (check first, it costs the most):**
- Build or brief leaking into the interface: framework, architecture or prompt words, database field names as labels, server state described in server terms. Keep a statement about where data goes when the user needs it to decide.
- A hint that repeats its button; a disabled button labelled with an instruction.
- Slogans where a noun or a task would do, especially on sign-in and empty screens.

**State:**
- A badge, dot or pill for a state that never changes (`Active`, `Verified`, `Live` on a static page), or an animation with nothing in progress. Status belongs to exceptions and work in flight.

**Hierarchy and decoration:**
- Small labels above headings that repeat the heading or number it for show.
- Cards inside cards, or a grid of identical boxes where the main task should stand out.
- Emoji as headings, bullets or controls.
- Gradients, glows, blur or scroll motion that signal no state and guide no action.

Cap this section at five findings; fold repeats into one with a count and two examples.
