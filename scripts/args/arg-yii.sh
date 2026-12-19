#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Add the test app of the step pack to the template: accounts in the database with roles, the guide\'s country table and the pages the code generator makes for it (a list with pages, sorting and filters, a record\'s page, the forms, deletion), flash messages. Without it the template as it comes (the welcome, about, contact and login pages).')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='With --install, make the default accounts administrator, editor and viewer (each its own role, @example.com, the workspace\'s shared password). What the test scenarios log in as.')
parser.add_argument('-v', '--yii-version',
                    default="",
                    help='The release of the official basic application template yiisoft/yii2-app-basic, 2.0.56 (the current one) by default. Example: --yii-version 2.0.56')
parser.add_argument('-d', '--development',
                    action='store_true',
                    default=False,
                    help='Leave the app in development mode (the debug page of an error, the debug toolbar, the code generator). By default it runs in production mode, as a live app does.')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the app in a browser when it is ready.')
ARGEOF
