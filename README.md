# @webship.co/workspace-yii

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-yii) · [GitHub](https://github.com/webship/workspace-yii) · [Issues](https://github.com/webship/workspace-yii/issues) · [Releases](https://github.com/webship/workspace-yii/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Yii for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes a
real app of the Yii framework, in containers (the official basic application template, and the test app of the step
pack: accounts in the database with roles, the guide's country table and the pages the framework's code generator
makes for it, with flash messages), a tool that runs the framework's own console and the app's Composer, the default accounts in their roles, the
[Yii step pack](https://github.com/webship/yii-steps) wired into the workspace's testing setup, and its AI
items (two agents, a skill, a command and two prompts), each listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): a Yii app is a row like any other, so the row menus the core
draws (start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its apps with a file of its
own (`.ddev/config.yii.yaml`), so the Tests menu of the row offers the plugin's test users (see
[The default accounts](#the-default-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`, and runs its app the way the
workspace's other PHP framework plugins do: a project of type php with the framework's code in the web container.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-yii --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate yii --with-needs                        # plugins.yii in settings.yml
bash core/scripts/plugins.sh --install yii                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure yii                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require yii --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove yii` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-yii-project.sh`, `cmd-tools-yii-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `yii-site-builder`, `yii-tester` | `ai-agents/` |
| The skill `yii-scenarios` | `ai-skills/` |
| The command `/yii-test` | `ai-commands/` |
| The prompts `yii-build-and-test`, `yii-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate yii --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install yii
```

Everything the builder runs for an app runs in containers, through the container tool the workspace already needs:
PHP, Composer, npm (which fetches the test app from the step pack's package) and the database are the containers'.
The plugin asks for no command of its own on the machine. Its apps run on DDEV, the workspace's default runtime; the
builder does not offer the other runtimes of the workspace yet.

An app is light: a web and a database container, each capped at 1 GB, about 300 MB of memory in use, on the images
the workspace's PHP projects share.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-yii-project.sh` | The builder, in the Build list as **Yii (the basic application template, with the test app)**, installed into every sites folder |
| `commands/cmd-tools-yii-cli.sh` | The framework's own console and the run of an app: what the app is, a console command, a Composer command, the mode, its log, what it holds, the default accounts |
| `scripts/functions/fun-yii.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_yii_users`, `add_yii_users`, `cancel_yii_users`, `testing_configure_yii`) |
| `scripts/args/arg-yii.sh`, `arg-yii-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature an app gets when testing is set up |
| `ai/agents/yii-site-builder.md` | The agent that builds and maintains apps with these commands |
| `ai/agents/yii-tester.md` | The agent that writes and runs scenarios with the Yii step pack |
| `ai/skills/yii-scenarios/` | The skill: the step pack's phrases by area, the traps found on a real app, three example features |
| `ai/commands/yii-test.md` | The slash command `/yii-test <site>`: set up, match every step, run, report |
| `ai/prompts/yii-build-and-test.md`, `yii-scenarios-for-an-area.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Yii here |
| `features/yii.feature` | Scenarios for the dashboard's own browser suite |

The test app itself (`site/` of `@webship-js/yii-steps`) is not copied here: the builder takes it from the step
pack's package at the release line it pins (`^2.0.0`), so the app the workspace builds is the one the pack's CI proves.
`YII_STEPS_SOURCE=<a package tarball or a checkout of the pack>` takes it from there instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from a CMS

A framework ships no fixed screens, and DDEV has no project type for this one. The plugin keeps the shape of the
reference and changes only this:

| | WordPress (the reference) | Yii |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=php --docroot=web`, PHP 8.4, MariaDB, nginx |
| Recognised by | The DDEV project type | The file `.ddev/config.yii.yaml`: the template release, whether the test app is in, and the plugin's claim on the project |
| Getting the code | `wp core download` | `composer create-project yiisoft/yii2-app-basic` in the web container |
| Install | `wp core install` | `--install` adds the test app of the step pack: its migrations (the access manager's tables, the user table, the country table), then the country pages made by the framework's code generator from the console (`gii/model`, `gii/crud`) |
| Accounts | WP-CLI | The test app's own console command (`php yii webship-test/users`) in the web container, the password in a file only its owner reads (never on a command line) |
| Mode | | Production (as a live app runs: `YII_DEBUG` false, `YII_ENV` "prod"); `--development` or `--mode development` for the debug page, the debug toolbar and the code generator |
| Removing it | `ddev delete` | The same |
| Tests menu of the row | Reads the project type | The plugin's claim: the core offers the plugin's test users (`yii`) |

No public domain and no account anywhere: the app answers at `https://<name>.ddev.site` through the container tool's
router. Yii is under the BSD-3-Clause licence.

## Users and roles

The accounts the plugin makes in the test app, the ones a scenario logs in as, each with a role of the framework's
access manager.

| User | Role | What they can do |
| --- | --- | --- |
| `administrator` | `administrator` | Read the country list and a country's page, add, update and delete countries |
| `editor` | `editor` | Read the list and a country's page, add and update countries |
| `viewer` | `viewer` | Read the list and a country's page |

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build an app

```bash
cd ~/workspace/dev
bash cmd-yii-project.sh yiisite --install --add-users                              # the current template, 2.0.56
bash cmd-yii-project.sh yiisite --yii-version 2.0.56 --install --add-users     # a release of the template
bash cmd-yii-project.sh yiisite --install --add-users --development                # left in development mode
bash cmd-yii-project.sh yiibare                                                    # the template as it comes
```

| Flag | What it does |
| --- | --- |
| `--install` | The test app of the step pack: accounts in the user table with roles, the guide's country table with twelve countries, and the pages the code generator makes for it (`/country`), behind the access control filter, with flash messages. Without it the template as it comes: the welcome, about, contact and login pages |
| `--add-users` | With `--install`: the accounts administrator, editor and viewer |
| `--yii-version <X.Y.Z>` | The release of the template, `2.0.56` (the current one) by default |
| `--development` | Leave the app in development mode (the debug page of an error, the debug toolbar, the code generator) |
| `--launch` | Open the app when it is ready |

The app answers at `https://yiisite.ddev.site`. A project of the same name is deleted first, with its database.
A build takes about three minutes (Composer in the container).

### Work on an app

```bash
bash cmd-tools-yii-cli.sh yiisite                                       # releases, address, mode, accounts
bash cmd-tools-yii-cli.sh yiisite --yii-cli help                    # the framework's own console in the web container
bash cmd-tools-yii-cli.sh yiisite --composer-script "show yiisoft/yii2"  # a Composer command of the app
bash cmd-tools-yii-cli.sh yiisite --mode development                    # or production
bash cmd-tools-yii-cli.sh yiisite --logs                                # the end of the web container's log
bash cmd-tools-yii-cli.sh yiisite --counts                              # the accounts and the countries the test app holds
bash cmd-tools-yii-cli.sh yiisite --add-users                           # the default accounts again
bash cmd-tools-yii-cli.sh yiisite --cancel-users                        # remove them
```

A value of `--yii-cli` that starts with a dash is joined to the flag with `=`, or the tool takes it for an option
of its own.

### The default accounts

| Account | Address | Role | Handle in the tests |
| --- | --- | --- | --- |
| `administrator` | `administrator@example.com` | administrator: add, update, delete | `administrator` |
| `editor` | `editor@example.com` | editor: add, update | `editor` |
| `viewer` | `viewer@example.com` | viewer: read | `viewer` |

Each account has the password of the workspace's other default lists and logs in with its user name. They are written
to the user table by the test app's own console command, run in the web container; the password goes in a file only its owner
reads, which is deleted right after (never on a command line). **Cancel** removes them. They are for local apps and
for tests.

The row's Tests menu offers **Add the test users** and **Cancel the test users** for an app this plugin claims: they
run the same list as

```bash
bash cmd-tools-add-users.sh yiisite yii       # the core's tool, with the plugin's list
bash cmd-tools-cancel-users.sh yiisite yii
```

An app built without `--install` has not the test app: the tools say so and change nothing.

### Test an app

```bash
bash cmd-tools-testing.sh yiisite                  # webship-js, the step pack, the users registry, a first feature
bash cmd-tools-testing.sh yiisite --run            # run the suite in the container
bash cmd-tools-testing.sh yiisite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a Yii app it also adds `@webship-js/yii-steps` to
`package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes the browser messages the
app's error statuses cause (400, 403, 404, 405, 500), the users registry (the handles above, overridable
with `CMS_<HANDLE>_USERNAME`, `_EMAIL` and `_PASSWORD`), the tags that keep the pack's assertions that must fail and its
development lane out of a normal run, and the app's address in place of the starter's `http://localhost:8080`. It
places `tests/features/site.feature` when the project has none, and makes sure the default accounts are in an app
with the test app. Run it again and it adds what is missing and keeps what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `yii-scenarios` lists them by
area):

```gherkin
Feature: The countries
  Scenario: A viewer reads the list but may not add to it
    Given I am a logged in user with the "viewer" user
    When I go to "/country"
    Then the list should show items 1-5 of 12
    And the list should have a row with "United States"
    But I should not have access to "/country/create"
```

`tests/features/site.feature` and the features of the step pack pass on an app built with `--install --add-users`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `yii-site-builder` | Build, maintain or remove an app with the commands above, in containers only |
| Agent | `yii-tester` | Set the testing stack up, look at the pages in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never creates an account in a suite and never writes a platform name into a step phrase |
| Skill | `yii-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the handles of the users registry, the traps found on a real app, and three features that pass on an app with the test app and the default accounts |
| Command | `/yii-test <site> [feature or @tag]` | Run the suite of an app from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `yii-build-and-test` | Start a session that builds an app, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `yii-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of an app |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh yii-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh yii-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh yii-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from
the folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout
are Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says
in words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI
as it is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/yii.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
