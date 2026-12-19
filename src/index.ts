/**
 * Yii for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/yii/ (with the first feature of an app), and its
 * AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills, the
 * command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in the
 * Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any other.
 * What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. A Yii app is a DDEV project of type php: the plugin claims it with .ddev/config.yii.yaml,
 * and the core's tools call its functions under yii.
 */
export const PLATFORM = 'yii';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-yii-project.sh', 'cmd-tools-yii-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['yii-site-builder', 'yii-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['yii-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['yii-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['yii-build-and-test', 'yii-scenarios-for-an-area'];

/** What the assistant is told about Yii in this workspace. */
export function assistantContext(): string {
  return [
    'Yii (a plugin, @webship.co/workspace-yii): an app is built with',
    '`bash cmd-yii-project.sh <name> --install --add-users` from a sites folder (dev, test, sandboxes, demos):',
    'the official basic application template of the Yii framework (yiisoft/yii2-app-basic 2.0.56 by default, with `--yii-version`),',
    'in a DDEV project of type php with the web docroot (PHP 8.4, MariaDB, each container capped at 1 GB) at https://<name>.ddev.site, in production mode (`--development` for the debug page, the debug toolbar and the code generator).',
    '`--install` adds the test app of the step pack @webship-js/yii-steps: accounts in the database with roles (the access manager in the database),',
    'the guide\'s country table and the pages the code generator makes for it (/country: a list five to a page with sorting and filters, a record\'s page, add and update forms, deletion after the browser\'s question),',
    'flash messages after each change, and one page that fails on purpose (/webship-test/error);',
    '`--add-users` makes the accounts administrator (add, update, delete), editor (add, update) and viewer (read), each @example.com with the workspace\'s shared password.',
    '`bash cmd-tools-yii-cli.sh <name>` says what the app is; `--yii-cli <command>` runs the framework\'s own console (php yii) in the web container,',
    '`--composer-script <command>` a Composer command of the app, `--mode production|development` switches the mode, `--logs` shows its log,',
    '`--counts` says what the test app holds, `--add-users` and `--cancel-users` manage the default accounts.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the Yii step pack; `--run` runs the suite.',
    `For Yii work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Only the open-source packages of the framework: never a paid package or a sign-in to any service.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
