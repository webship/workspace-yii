#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The Yii project in this workspace.')
parser.add_argument('-c', '--yii-cli',
                    default="_none_",
                    help='A command of the framework\'s own console (php yii) and its options, run in the web container (help, migrate/history, cache/flush-all, gii/model ...). A value that starts with a dash is joined to the flag with =. Example: --yii-cli help')
parser.add_argument('-s', '--composer-script',
                    default="_none_",
                    help='A Composer command or script of the app, run in the web container (show yiisoft/yii2, validate, outdated ...). Example: --composer-script "show yiisoft/yii2"')
parser.add_argument('-m', '--mode',
                    default="_none_",
                    help='Put the app in production or development mode (development: the debug page of an error, the debug toolbar and the code generator). Example: --mode development')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the web container\'s log.')
parser.add_argument('--counts',
                    action='store_true',
                    default=False,
                    help='Say what the test app holds (the accounts, their roles and the countries), to compare test runs.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Make the default accounts administrator, editor and viewer again (their passwords and roles back).')
parser.add_argument('-x', '--cancel-users',
                    action='store_true',
                    default=False,
                    help='Remove the default accounts from the users table.')
ARGEOF
