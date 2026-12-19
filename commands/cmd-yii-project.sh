#!/usr/bin/env bash

# workspace-name: Yii (the basic application template, with the test app)

# Installed by the Yii plugin (plugins.sh --install yii); __WORKSPACE__ is the workspace it was installed into.
#
# Build an app of the Yii framework in containers: the official basic application template (yiisoft/yii2-app-basic),
# in a project of type php with the web docroot at https://<name>.ddev.site, in production mode. With --install the
# test app of the step pack (accounts in the database with roles, the guide's country table and the pages the
# framework's code generator makes for it: a list with pages, sorting and filters, a record's page, the forms, deletion
# after the browser's question, flash messages); with --add-users its default accounts administrator, editor, viewer.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="yii";
distribution_title="Yii";
distribution_webroot="web";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/yii/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/yii/args/arg-yii.sh || exit 1 ;

shift $#;

yii_build ;
