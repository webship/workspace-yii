#!/usr/bin/env bash

# Installed by the Yii plugin (plugins.sh --install yii); __WORKSPACE__ is the workspace it was installed into.
#
# The framework's own console and the run of one Yii app of this workspace, in its containers: say what the app is,
# run a console command (php yii ...) or a Composer command of the app, put it in production or development mode, show
# its log, say what the test app holds, add or cancel the default accounts. Nothing here runs on the host.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="yii";

ARGPARSE_DESCRIPTION="Run the framework's own console for a Yii app of __WORKSPACE__: status, a console command, a Composer command, the mode, its log, what it holds, the default accounts"
# The args file comes with the plugin: core/scripts/plugins/yii/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/yii/args/arg-yii-cli.sh || exit 1 ;

shift $#;

yii_cli_tool ;
