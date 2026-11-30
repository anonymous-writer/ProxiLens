import Clutter from 'gi://Clutter';
import GLib from 'gi://GLib';
import St from 'gi://St';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

/*
 * GNOME Shell remains the registered PolkitAuthenticationAgent. This
 * extension only submits the choice expected by ProxiLens PAM; it cannot
 * grant authorization itself.
 *
 * Duo is selected automatically after a short grace period. During that
 * period P switches to Ubuntu password without requiring Enter. Enter or D
 * selects Duo immediately. After the grace period, PAM waits for Duo and P
 * is intentionally no longer available.
 */
export default class ProxiLensPolkitHotkey extends Extension {
    enable() {
        this._stage = global.stage;
        this._capturedEventId = this._stage.connect(
            'captured-event',
            this._onCapturedEvent.bind(this)
        );
        this._pendingEntry = null;
        this._lastSubmittedEntry = null;
        this._autoSubmitSourceId = 0;
        this._watchSourceId = GLib.timeout_add(
            GLib.PRIORITY_DEFAULT,
            100,
            () => this._watchFocusedEntry()
        );
        console.log('ProxiLens: Polkit-Tastenkürzel aktiviert (Duo automatisch)');
    }

    _findProxiLensEntry() {
        let actor = this._stage.get_key_focus();
        while (actor) {
            if (actor instanceof St.PasswordEntry &&
                typeof actor.get_text === 'function' &&
                typeof actor.set_text === 'function' &&
                actor.clutter_text &&
                typeof actor.hint_text === 'string' &&
                actor.hint_text.startsWith('ProxiLens:')) {
                return actor;
            }
            actor = actor.get_parent?.() ?? null;
        }
        return null;
    }

    _cancelAutoSubmit() {
        if (this._autoSubmitSourceId) {
            GLib.source_remove(this._autoSubmitSourceId);
            this._autoSubmitSourceId = 0;
        }
    }

    _submitChoice(entry, choice) {
        this._cancelAutoSubmit();
        this._lastSubmittedEntry = entry;
        this._pendingEntry = null;
        entry.set_text(choice);
        entry.clutter_text.emit('activate');
        return Clutter.EVENT_STOP;
    }

    _watchFocusedEntry() {
        const entry = this._findProxiLensEntry();
        if (!entry) {
            this._cancelAutoSubmit();
            this._pendingEntry = null;
            this._lastSubmittedEntry = null;
            return GLib.SOURCE_CONTINUE;
        }
        if (entry === this._lastSubmittedEntry || entry === this._pendingEntry)
            return GLib.SOURCE_CONTINUE;

        this._pendingEntry = entry;
        this._cancelAutoSubmit();
        this._autoSubmitSourceId = GLib.timeout_add(
            GLib.PRIORITY_DEFAULT,
            2500,
            () => {
                this._autoSubmitSourceId = 0;
                const focusedEntry = this._findProxiLensEntry();
                if (focusedEntry === entry && this._pendingEntry === entry) {
                    console.log('ProxiLens: Duo-Auswahl automatisch bestätigt');
                    this._submitChoice(entry, 'D');
                } else {
                    this._pendingEntry = null;
                }
                return GLib.SOURCE_REMOVE;
            }
        );
        return GLib.SOURCE_CONTINUE;
    }

    _onCapturedEvent(_stage, event) {
        if (event.type() !== Clutter.EventType.KEY_PRESS)
            return Clutter.EVENT_PROPAGATE;
        const entry = this._findProxiLensEntry();
        if (!entry)
            return Clutter.EVENT_PROPAGATE;

        const key = event.get_key_symbol();
        if (key === Clutter.KEY_p || key === Clutter.KEY_P) {
            console.log('ProxiLens: Ubuntu-Passwort manuell gewählt');
            return this._submitChoice(entry, 'P');
        }
        if (key === Clutter.KEY_Return || key === Clutter.KEY_KP_Enter ||
            key === Clutter.KEY_d || key === Clutter.KEY_D) {
            return this._submitChoice(entry, 'D');
        }
        return Clutter.EVENT_PROPAGATE;
    }

    disable() {
        this._cancelAutoSubmit();
        if (this._watchSourceId) {
            GLib.source_remove(this._watchSourceId);
            this._watchSourceId = 0;
        }
        if (this._capturedEventId) {
            this._stage.disconnect(this._capturedEventId);
            this._capturedEventId = 0;
        }
        this._pendingEntry = null;
        this._lastSubmittedEntry = null;
        this._stage = null;
        console.log('ProxiLens: Polkit-Tastenkürzel deaktiviert');
    }
}
