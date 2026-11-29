// LLM-generated output follows. Feels more appropriate here than anywhere else
// in my dotfiles.


// Vim-mode modal editor for pi.
//
// Pi's keybindings.json only remaps single keys, so to get a real
// normal/insert split in the prompt editor we replace the editor component
// via ctx.ui.setEditorComponent (pi docs "Pattern 7", see
// examples/extensions/modal-editor.ts).
//
// Insert mode delegates to pi's default editor, whose defaults already match
// my zsh insert-mode muscle memory (ctrl+w, ctrl+u, ctrl+left/right,
// ctrl+a/e, ctrl+k). Normal mode implements the core vim motions by feeding
// the editor the raw byte sequences it matches against its default keybinding
// ids; only sequences that work in both legacy and Kitty-keyboard-protocol
// modes are used, so behaviour is stable across terminals.
//
// Reload with /reload (extensions in ~/.pi/agent/extensions/ are hot-reloaded).

import { CustomEditor, type ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { matchesKey, truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

type Mode = "normal" | "insert";

// Raw input sequences that pi's editor matches against its default keybinding
// ids. Chosen to work in both legacy and Kitty-keyboard-protocol modes.
const SEQ = {
    left: "\x1b[D",         // "left"      -> tui.editor.cursorLeft
    right: "\x1b[C",        // "right"     -> tui.editor.cursorRight
    up: "\x1b[A",           // "up"        -> tui.editor.cursorUp
    down: "\x1b[B",         // "down"      -> tui.editor.cursorDown
    home: "\x1b[H",         // "home"      -> tui.editor.cursorLineStart (vim 0)
    end: "\x1b[F",          // "end"       -> tui.editor.cursorLineEnd    (vim $)
    delete: "\x1b[3~",      // "delete"    -> tui.editor.deleteCharForward (vim x)
    wordLeft: "\x1bb",      // "alt+left"  -> tui.editor.cursorWordLeft   (vim b)
    wordRight: "\x1bf",     // "alt+right" -> tui.editor.cursorWordRight  (vim w)
    delWordBack: "\x17",    // ctrl+w      -> tui.editor.deleteWordBackward
    delLineStart: "\x15",   // ctrl+u      -> tui.editor.deleteToLineStart
    delLineEnd: "\x0b",     // ctrl+k      -> tui.editor.deleteToLineEnd
    undo: "\x1f",           // ctrl+-      -> tui.editor.undo             (vim u)
    newline: "\n",          // direct \n   -> editor addNewLine           (vim o/O)
};

class VimEditor extends CustomEditor {
    mode: Mode = "insert";
    // Pending operator awaiting its motion, e.g. "d" after pressing d.
    pending: "d" | null = null;

    handleInput(data: string): void {
        // Escape: leave insert mode; in normal mode, pass through so pi aborts
        // the agent / closes menus (handled by CustomEditor).
        if (matchesKey(data, "escape")) {
            if (this.mode === "insert") {
                this.mode = "normal";
                this.pending = null;
                return;
            }
            super.handleInput(data);
            return;
        }

        // Insert mode: delegate to pi's editor. ctrl+j / ctrl+k also drive any
        // open autocomplete menu via keybindings.json (tui.select.up/down).
        if (this.mode === "insert") {
            super.handleInput(data);
            return;
        }

        // Normal mode ---

        // Operator-pending: we pressed d, now await the motion.
        if (this.pending === "d") {
            this.pending = null;
            if (data === "d") {
                // dd: clear the current line (delete to start, then to end).
                super.handleInput(SEQ.delLineStart);
                super.handleInput(SEQ.delLineEnd);
                return;
            }
            if (data === "w") {
                // dw: move past the next word, then delete back to the origin.
                // alt+d is Kitty-protocol-guarded, so use word-right + del-word-back.
                super.handleInput(SEQ.wordRight);
                super.handleInput(SEQ.delWordBack);
                return;
            }
            // Unknown motion: cancel the operator, like vim.
            return;
        }

        switch (data) {
            case "h": super.handleInput(SEQ.left); return;
            case "j": super.handleInput(SEQ.down); return;
            case "k": super.handleInput(SEQ.up); return;
            case "l": super.handleInput(SEQ.right); return;
            case "w": super.handleInput(SEQ.wordRight); return;
            case "b": super.handleInput(SEQ.wordLeft); return;
            case "0": super.handleInput(SEQ.home); return;
            case "$": super.handleInput(SEQ.end); return;
            case "i": this.mode = "insert"; return;
            case "a": // append: step right, then insert
                this.mode = "insert";
                super.handleInput(SEQ.right);
                return;
            case "o": // open line below, then insert
                super.handleInput(SEQ.end);
                super.handleInput(SEQ.newline);
                this.mode = "insert";
                return;
            case "O": // open line above, then insert
                super.handleInput(SEQ.home);
                super.handleInput(SEQ.newline);
                this.mode = "insert";
                return;
            case "x": super.handleInput(SEQ.delete); return;
            case "d": this.pending = "d"; return;
            case "u": super.handleInput(SEQ.undo); return;
        }

        // Unbound single printable char: swallow it (vim normal mode ignores
        // unknown letters). Everything else (ctrl+c, ctrl+d, ctrl+l, ctrl+p,
        // arrows, page keys, ...) is passed through so app keybindings work.
        if (data.length === 1 && data.charCodeAt(0) >= 32) return;
        super.handleInput(data);
    }

    render(width: number): string[] {
        const lines = super.render(width);
        if (lines.length === 0) return lines;

        // Show a -- NORMAL -- / -- INSERT -- badge on the editor border.
        const label = this.mode === "normal" ? " NORMAL " : " INSERT ";
        const last = lines.length - 1;
        if (visibleWidth(lines[last]!) >= label.length) {
            lines[last] = truncateToWidth(lines[last]!, width - label.length, "") + label;
        }
        return lines;
    }
}

export default function (pi: ExtensionAPI) {
    pi.on("session_start", (_event, ctx) => {
        ctx.ui.setEditorComponent((tui, theme, kb) => new VimEditor(tui, theme, kb));
    });
}
