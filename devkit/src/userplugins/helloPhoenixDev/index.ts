/*
 * Sample CUSTOM plugin for the Vencord-Phoenix DEVELOPMENT build.
 *
 * Location matters: anything under src/userplugins/ is auto-globbed into
 * every dev build (see scripts/build/common.mjs -> globPlugins). Drop your
 * own folder here, run `pnpm buildDev` (or `pnpm watch`), and it appears in
 * Discord Settings -> Vencord -> Plugins. No registration needed.
 *
 * This sample logs on start/stop, adds a settings toggle, and listens for
 * MESSAGE_CREATE events so you can see it working in the Discord console
 * (Ctrl+Shift+I). Copy this folder, rename it, change the plugin name.
 */

import { definePluginSettings } from "@api/Settings";
import { Logger } from "@utils/Logger";
import definePlugin, { OptionType } from "@utils/types";
import { FluxDispatcher } from "@webpack/common";

const logger = new Logger("HelloPhoenixDev");

const settings = definePluginSettings({
    greetOnStart: {
        type: OptionType.BOOLEAN,
        description: "Log a greeting when the plugin starts",
        default: true
    },
    shout: {
        type: OptionType.BOOLEAN,
        description: "Log the first words of every message you receive",
        default: false
    }
});

export default definePlugin({
    name: "HelloPhoenixDev",
    description: "Sample custom plugin for the Vencord-Phoenix dev build. Logs to the console and can peek at messages.",
    authors: [{ name: "Matei02355", id: 0n }],
    settings,

    start() {
        if (settings.store.greetOnStart) {
            logger.info("Hello from your custom plugin! Edit src/userplugins/helloPhoenixDev/index.ts and rebuild with pnpm watch.");
        }
        if (settings.store.shout) {
            FluxDispatcher.addInterceptor((e: any) => {
                if (e.type === "MESSAGE_CREATE") {
                    logger.info("Message:", String(e.message?.content ?? "").slice(0, 80));
                }
                return false; // never block the original event
            });
        }
    },

    stop() {
        logger.info("HelloPhoenixDev stopped.");
    }
});
