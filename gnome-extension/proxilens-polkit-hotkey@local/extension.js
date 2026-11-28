import Clutter from 'gi://Clutter';
import St from 'gi://St';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

/*
 * ProxiLens Polkit hotkey integration for GNOME Shell 50.
 *
 * GNOME Shell remains the registered PolkitAuthenticationAgent. This
 * extension augments only the focused ProxiLens PAM choice entry; it does
 * not register a competing agent and cannot grant authorization itself.
 *
 * PAM receives "P" for password fallback or "D" for "continue waiting for
 * Duo". The PAM module then makes the actual authentication decision.
 */
export default class ProxiLensPolkitHotkey extends Extension {
    enable() {
        this._stage = global.stage;
        this._capturedEventId = this._stage.connect(
            'captured-event',
            this._onCapturedEvent.bind(this)
        );
        console.log('ProxiLens: Polkit-Tastenkürzel aktiviert');
    }

    _findProxiLensEntry() {
        let actor = this._stage.get_key_focus();
        while (actor) {
            // GNOME Shell's Polkit dialog uses St.PasswordEntry. Check the
            // prompt hint so we never intercept ordinary password dialogs.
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

    _onCapturedEvent(_stage, event) {
        if (event.type() !== Clutter.EventType.KEY_PRESS)
            return Clutter.EVENT_PROPAGATE;

        const key = event.get_key_symbol();
        const isPasswordFallback = key === Clutter.KEY_p || key === Clutter.KEY_P;
        const isWaitForDuo = key === Clutter.KEY_Return || key === Clutter.KEY_KP_Enter;

        if (!isPasswordFallback && !isWaitForDuo)
            return Clutter.EVENT_PROPAGATE;

        const entry = this._findProxiLensEntry();
        if (!entry)
            return Clutter.EVENT_PROPAGATE;

        // Submit the one-character control response directly to the existing
        // PolkitAgent.Session. This is not a password and is only accepted by
        // the ProxiLens PAM choice prompt.
        entry.set_text(isPasswordFallback ? 'P' : 'D');
        entry.clutter_text.emit('activate');
        return Clutter.EVENT_STOP;
    }

    disable() {
        if (this._capturedEventId) {
            this._stage.disconnect(this._capturedEventId);
            this._capturedEventId = 0;
        }
        this._stage = null;
        console.log('ProxiLens: Polkit-Tastenkürzel deaktiviert');
    }
}
