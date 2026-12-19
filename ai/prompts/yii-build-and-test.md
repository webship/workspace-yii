Build an app of the Yii framework with the test app and its default accounts in a sites folder and prove it with its first webship-js feature.

The launch command below is for Claude Code, the default; the text between the triple quotes can be given to another AI CLI as it is.

```
claude --permission-mode bypassPermissions """
Build the Yii app named <name> from the template release <2.0.56|X.Y.Z> with the test app and its default accounts in this sites folder and test it with webship-js
# ~/workspace/<dev|test|sandboxes|demos> · https://<name>.ddev.site · container-based (DDEV by default)
# the builder deletes a project of the same name first: stop if <name> is an app somebody still needs
# a project of type php (PHP 8.4, MariaDB, each container capped at 1 GB, about 300 MB in use): check free -g and df -h / first, build one app at a time
# nothing on the host: PHP, Composer and the database run in their containers; only the framework's open-source packages, no account anywhere
# a feature to write or a run to read: the book Automated Functional Testing Recipes first (its README.md, then the matching chapter), from .claude/automated-functional-testing-recipes/ in the project, ~/.claude/automated-functional-testing-recipes/ or https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes

1. bash cmd-yii-project.sh <name> --yii-version <2.0.56|X.Y.Z> --install --add-users
   (the basic application template, the test app, the accounts administrator, editor and viewer)
2. bash cmd-tools-yii-cli.sh <name>
   tell me the releases, the address, the mode and the accounts it lists
3. bash cmd-tools-testing.sh <name>
   webship-js, the step pack, the users registry and tests/features/site.feature
4. bash cmd-tools-testing.sh <name> --dry-run --path tests/features/site.feature
5. bash cmd-tools-testing.sh <name> --run --path tests/features/site.feature

If a command fails, show the line that failed and stop. Do not retry with other flags.
When the feature is green: the address, the releases, how many scenarios and steps passed.
Then ask me whether to keep the app or remove it with: bash cmd-tools-remove.sh <name>
"""
```
