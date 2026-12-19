#!/usr/bin/env bash

# Yii for the Webship Workspace: build an app of the Yii framework from its official basic application template, with
# the test app of the step pack (accounts in the database with roles, the guide's country table and the pages the
# framework's code generator makes for it, flash messages), make its default accounts, run its own console, and wire
# its step pack into the testing setup.
#
# Placed by `plugins.sh --install yii` in core/scripts/plugins/yii/functions/, where bootstrap sources it after
# the core's own functions. Everything runs in containers (DDEV by default: `ddev composer …`, `ddev exec php yii …`),
# never on the host. No paid package, no trial, no sign-in to any service.
#
# DDEV has no project type for this framework, so an app of this plugin is a project of type php that the plugin
# claims with a file of its own (.ddev/config.yii.yaml, written by the builder: the template release and whether
# the test app is in), and four names are the ones the core's tools look for:
#   set_yii_users          the default accounts                              (cmd-tools-add-users.sh <project> yii)
#   add_yii_users          make them in the app's users table                (the same tool, and --add-users of the builder)
#   cancel_yii_users       remove them again                                 (cmd-tools-cancel-users.sh <project> yii)
#   testing_configure_yii  the step pack in the testing stack                (cmd-tools-testing.sh <project>)

# The step pack a Yii app is tested with, and the release line it is required at. The test app the builder adds
# ships in that package (its site/ folder): the builder takes it from the release line below, or from the package
# tarball or folder YII_STEPS_SOURCE names.
readonly YII_STEPS_PACKAGE='@webship-js/yii-steps';
readonly YII_STEPS_VERSION='^2.0.0';

# The template release the builder makes an app from when none is asked for, and where the project lives in the web
# container.
readonly YII_DEFAULT_VERSION='2.0.56';
readonly YII_ROOT='/var/www/html';

# The default accounts, the ones a scenario logs in as: each signs in with its user name and has the role of the same
# name in the app's access manager (administrator: add, update and delete countries; editor: add and update; viewer:
# read).
# Accounts are configuration: a test suite never creates or deletes one.
function set_yii_users() {
  users=(administrator editor viewer);
  local user ;
  for user in "${users[@]}" ; do
    printf -v "user_${user}_name" '%s' "${user}" ;
    printf -v "user_${user}_mail" '%s' "${user}@example.com" ;
    printf -v "user_${user}_password" '%s' 'dD.123123ddd' ;
    printf -v "user_${user}_role" '%s' "${user}" ;
  done
}

# Is this folder an app of this plugin? The builder leaves .ddev/config.yii.yaml in it.
function yii_is_project() {
  [ -f "$1/.ddev/config.yii.yaml" ] ;
}

# Go to the project a tool was asked about, or say why not.
function yii_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! yii_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a Yii app of this plugin (it has no .ddev/config.yii.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# Has the app the test app of the step pack (built with --install)?
function yii_is_installed() {
  grep -q '^  - YII_TEST_APP=true$' "${1:-.}/.ddev/config.yii.yaml" 2>/dev/null ;
}

# The plugin's claim on the project, and what the web container is told: the template release and whether the test app
# is in. Also a memory cap for the web and database containers.
function yii_write_ddev_config() {
  local project_path="$1" version="$2" install="$3" ;
  cat > "${project_path}/.ddev/config.yii.yaml" <<YAMLEOF
# The claim of the workspace's Yii plugin on this project (an app of the framework, from the official basic
# application template). Written by the Yii builder of the workspace; build again rather than editing by hand.
web_environment:
  - YII_TEMPLATE_VERSION=${version}
  - YII_TEST_APP=${install}
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.yii-memory.yaml" <<YAMLEOF
# The memory cap of the containers of this Yii app (written by the Yii builder of the workspace).
services:
  web:
    mem_limit: 1g
  db:
    mem_limit: 1g
YAMLEOF
}

# The test app of the step pack, in <project>/.webship-test-app/: the site/ folder of the package, from the tarball or
# folder YII_STEPS_SOURCE names, else from npm at the release line of this plugin (npm runs in the web container).
function yii_fetch_test_app() {
  local project_path="$1" ;
  local dir="${project_path}/.webship-test-app" ;
  rm -rf "${dir}" && mkdir -p "${dir}" || return 1 ;
  if [ -n "${YII_STEPS_SOURCE:-}" ] && [ -d "${YII_STEPS_SOURCE}/site" ] ; then
    cp -a "${YII_STEPS_SOURCE}/site/." "${dir}/" || return 1 ;
  elif [ -n "${YII_STEPS_SOURCE:-}" ] && [ -f "${YII_STEPS_SOURCE}" ] ; then
    tar -xzf "${YII_STEPS_SOURCE}" -C "${dir}" --strip-components=2 package/site || return 1 ;
  else
    ddev exec "cd /tmp && rm -f webship-js-yii-steps-*.tgz && npm pack --silent '${YII_STEPS_PACKAGE}@${YII_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-yii-steps-*.tgz -C ${YII_ROOT}/.webship-test-app --strip-components=2 package/site && rm -f webship-js-yii-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -f "${dir}/bin/webship-test-install.php" ] || { echo "The test app of ${YII_STEPS_PACKAGE} has no bin/webship-test-install.php." ; return 1 ; } ;
}

# The test app: its files wired into the template's configuration, its tables and the role tables of the access
# manager, then the pages of the country table made by the framework's code generator from the console (on the test
# app's base classes: the model leaves a flash message after each change, the controller holds the access rules).
function yii_add_test_app() {
  local project_path="$1" ;
  yii_fetch_test_app "${project_path}" || { echo "The test app could not be fetched from ${YII_STEPS_PACKAGE}." ; return 1 ; } ;
  cp -a "${project_path}/.webship-test-app/." "${project_path}/" && rm -rf "${project_path}/.webship-test-app" ;
  ddev exec php bin/webship-test-install.php < /dev/null || return 1 ;
  ddev exec php yii migrate --interactive=0 --migrationPath=@yii/rbac/migrations < /dev/null || return 1 ;
  ddev exec php yii migrate --interactive=0 < /dev/null || return 1 ;
  echo "The pages of the country table, made by the framework's code generator." ;
  ddev exec "php yii gii/model --interactive=0 --overwrite=1 --tableName=country --modelClass=Country --ns='app\\models' --baseClass='app\\models\\WebshipTestRecord' \
    && php yii gii/crud --interactive=0 --overwrite=1 --modelClass='app\\models\\Country' --searchModelClass='app\\models\\CountrySearch' --controllerClass='app\\controllers\\CountryController' --baseControllerClass='app\\components\\WebshipTestController' --viewPath=@app/views/country" < /dev/null || return 1 ;
}

# The official basic application template, with Composer in the web container (its post-create script writes the
# cookie validation key).
function yii_template() {
  local version="$1" ;
  ddev exec "rm -rf /tmp/app && composer create-project --no-interaction --no-progress yiisoft/yii2-app-basic:${version} /tmp/app \
    && cp -a /tmp/app/. ${YII_ROOT}/ && rm -rf /tmp/app" < /dev/null ;
}

# Production mode (as a live app runs: no debug information, no debug toolbar, no code generator) or development mode,
# the way the template sets them: the YII_DEBUG and YII_ENV constants of web/index.php.
function yii_mode() {
  local mode="$1" debug env ;
  case "${mode}" in
    production) debug='false' ; env='prod' ;;
    development) debug='true' ; env='dev' ;;
    *) echo "The mode is production or development, not ${mode}." ; return 1 ;;
  esac
  [ -f web/index.php ] || { echo "No web/index.php in ${PWD}." ; return 1 ; } ;
  sed -i -E "s#^(//[[:space:]]*)?defined\('YII_DEBUG'\) or define\('YII_DEBUG', [a-z]+\);#defined('YII_DEBUG') or define('YII_DEBUG', ${debug});#; s#^(//[[:space:]]*)?defined\('YII_ENV'\) or define\('YII_ENV', '[a-z]+'\);#defined('YII_ENV') or define('YII_ENV', '${env}');#" web/index.php || return 1 ;
  grep -q "define('YII_ENV', '${env}')" web/index.php || { echo "web/index.php: the YII_DEBUG and YII_ENV lines were not found." ; return 1 ; } ;
}

# The mode the app runs in, from web/index.php.
function yii_current_mode() {
  if grep -q "^defined('YII_ENV') or define('YII_ENV', 'dev');" web/index.php 2>/dev/null ; then echo development ; else echo production ; fi
}

# The template and the framework releases the app runs.
function yii_versions() {
  local framework template ;
  framework="$(ddev composer show yiisoft/yii2 < /dev/null 2>/dev/null | awk '$1 == "versions" {print $NF}')" ;
  template="$(sed -n 's/^  - YII_TEMPLATE_VERSION=//p' .ddev/config.yii.yaml)" ;
  echo "Yii ${framework:-(unknown)} (basic application template ${template:-unknown})" ;
}

# Build an app from nothing: the project, the official basic application template; with --install the test app of the
# step pack, with --add-users its default accounts; production mode unless --development.
function yii_build() {
  trim_project_name ;
  local base_url="https://${PROJECT_NAME}.ddev.site" ;
  local version="${YII_VERSION:-${YII_DEFAULT_VERSION}}" ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;
  local install='false' ;

  if ! [[ "${version}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ; then
    echo "--yii-version takes a release of the basic application template such as ${YII_DEFAULT_VERSION} (the default), not ${version}. Nothing was changed." ;
    exit 1 ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] && [ "${INSTALL}" != 'yes' ] ; then
    echo "--add-users needs --install: the default accounts live in the user table of the test app." ;
    exit 1 ;
  fi
  if [ ${#PROJECT_NAME} -gt 40 ] || ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9][a-z0-9-]*$ ]] ; then
    echo "The project name ${PROJECT_NAME} must be small letters, digits and dashes (its address and its containers take it). Nothing was changed." ;
    exit 1 ;
  fi
  [ "${INSTALL}" == 'yes' ] && install='true' ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  # A project of the same name goes first, with its containers and volumes.
  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  ddev config --project-type=php --docroot=web --project-name=${PROJECT_NAME} --php-version=8.4 \
    --webserver-type=nginx-fpm --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  yii_write_ddev_config "${project_path}" "${version}" "${install}" || exit 1 ;
  ddev_up start -y < /dev/null || exit 1 ;

  echo "The official basic application template ${version}, with Composer in the web container." ;
  yii_template "${version}" || { echo "composer create-project yiisoft/yii2-app-basic:${version} failed." ; exit 1 ; } ;
  if [ "${INSTALL}" == 'yes' ] ; then
    yii_add_test_app "${project_path}" || { echo "The test app could not be added." ; exit 1 ; } ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] ; then
    set_yii_users ;
    yii_write_accounts add || { echo "The default accounts could not be made." ; exit 1 ; } ;
  fi
  if [ "${DEVELOPMENT}" == 'yes' ] ; then
    yii_mode development || exit 1 ;
  else
    yii_mode production || exit 1 ;
  fi

  echo "${doc_name} ${PROJECT_NAME} has been built: $(yii_versions), at ${base_url} ($([ "${DEVELOPMENT}" == 'yes' ] && echo development || echo production) mode)." ;
  if [ "${INSTALL}" == 'yes' ] && [ "${ADD_USERS}" == 'yes' ] ; then
    echo "The default accounts: administrator, editor, viewer (each its own role, @example.com, the workspace's shared password); the countries at ${base_url}/country." ;
  elif [ "${INSTALL}" == 'yes' ] ; then
    echo "The test app is in; add the default accounts with cmd-tools-yii-cli.sh ${PROJECT_NAME} --add-users." ;
  else
    echo "The template as it comes (built without --install): the welcome, about, contact and login pages." ;
  fi
  users=() ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch "${base_url}" ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The default accounts in the user table, through the test app's own console command: `add` makes or resets them,
# `cancel` removes them. The password goes in a file only its owner reads, which the command reads and this function
# deletes: never on a command line.
function yii_write_accounts() {
  local action="$1" list="" user user_role user_password password_file ;
  for user in "${users[@]}" ; do
    user_role="user_${user}_role" ;
    list="${list:+${list},}${user}:${!user_role}" ;
  done
  user_password="user_${users[0]}_password" ;
  password_file="runtime/.webship-test-password" ;
  ( umask 077 ; printf '%s\n' "${!user_password}" > "${password_file}" ) || return 1 ;
  ddev exec env "WEBSHIP_TEST_PASSWORD_FILE=${password_file}" "WEBSHIP_TEST_USERS=${list}" php yii webship-test/users "${action}" < /dev/null ;
  local status=$? ;
  rm -f "${password_file}" ;
  return ${status} ;
}

# Make the default accounts in the user table (an account that is there already gets its password and role back).
function add_yii_users() {
  yii_enter_project || return 1 ;
  if ! yii_is_installed ; then
    echo "${PROJECT_NAME} has not the test app (it was built without --install): build it again with --install." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user user_name user_mail user_role ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name"; user_mail="user_${user}_mail"; user_role="user_${user}_role";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo "      User mail: ${!user_mail}";
    echo "  User password: the workspace's shared password";
    echo "      User role: ${!user_role}";
    echo " ================================================================= ";
  done
  local status=0 ;
  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || status=1 ;
  fi
  yii_write_accounts add || status=1 ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${status} ;
}

# Remove the default accounts from the user table.
function cancel_yii_users() {
  yii_enter_project || return 1 ;
  if ! yii_is_installed ; then
    echo "${PROJECT_NAME} has not the test app (it was built without --install)." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user user_name ;
  for user in "${users[@]}" ; do
    user_name="user_${user}_name";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!user_name}";
    echo " ================================================================= ";
  done
  local status=0 ;
  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || status=1 ;
  fi
  yii_write_accounts cancel || status=1 ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${status} ;
}

# What cmd-tools-yii-cli.sh does: the first of --yii-cli, --composer-script, --mode, --logs, --counts, --add-users,
# --cancel-users that was asked for; with none of them, what the app is.
function yii_cli_tool() {
  trim_project_name ;
  yii_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${YII_CLI}" == '_none_' ] ; then
    ddev exec "php yii ${YII_CLI}" < /dev/null ;
    exit $? ;
  fi
  if [ ! "${COMPOSER_SCRIPT}" == '_none_' ] ; then
    ddev composer ${COMPOSER_SCRIPT} < /dev/null ;
    exit $? ;
  fi

  if [ ! "${MODE}" == '_none_' ] ; then
    case "${MODE}" in
      production|development) yii_mode "${MODE}" || exit 1 ; echo "${PROJECT_NAME} runs in ${MODE} mode." ;;
      *) echo "--mode takes production or development, not ${MODE}." ; exit 1 ;;
    esac
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s web --tail 200 < /dev/null ;
  elif [ "${COUNTS}" == 'yes' ] ; then
    if yii_is_installed ; then
      ddev exec php yii webship-test/counts < /dev/null ;
    else
      echo "${PROJECT_NAME} has not the test app (it was built without --install): nothing to count." ;
    fi
  elif [ "${ADD_USERS}" == 'yes' ] ; then
    set_yii_users ;
    add_yii_users ;
  elif [ "${CANCEL_USERS}" == 'yes' ] ; then
    set_yii_users ;
    cancel_yii_users ;
  else
    echo "${doc_name}/${PROJECT_NAME}: $(yii_versions)" ;
    echo "  the app:             https://${PROJECT_NAME}.ddev.site" ;
    echo "  mode:                $(yii_current_mode)" ;
    if yii_is_installed ; then
      echo "  the test app:        /site/login, /country (the accounts: administrator, editor, viewer, each @example.com, the workspace's shared password)" ;
    else
      echo "  the template as it comes (built without --install): no test app, no accounts" ;
    fi
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a Yii app. The core's testing_configure calls this in the project folder
# once webship-js is scaffolded and before the dependencies are installed; for a project that is not one of this
# plugin's it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own, gives cucumber.js
# the tags that keep the pack's assertions that must fail and its development lane out of a normal run, the browser
# messages the app's error statuses cause, and the users registry of the default accounts (a handle a scenario reads,
# mapped to an account), and writes a first feature when the project has none of its own. Every part is skipped when it
# is already there, so a second run adds what the first missed and never resets a suite.
function testing_configure_yii() {
  local project_path="$1";
  yii_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Yii: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Yii step pack (${YII_STEPS_PACKAGE} ${YII_STEPS_VERSION}).";
  set_yii_users ;
  local registry="" user user_mail user_password ;
  for user in "${users[@]}" ; do
    user_mail="user_${user}_mail"; user_password="user_${user}_password";
    registry="${registry}${user}|${!user_mail}|${!user_password}"$'\n' ;
  done

  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${YII_STEPS_PACKAGE}" "${YII_STEPS_VERSION}" 'CMS' "${registry}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, prefix, registry, address = sys.argv[1:7]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=4) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail, and its development lane, are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail and not @development',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail and the development lane out of a normal run')

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
pad = world.group(1) + '  '
additions = []
if not re.search(r"^[ \t]*javascript:", src, re.M):
    additions += [
        pad + "// Left out: the browser logs \"Failed to load resource ... status of N\" for every page that answers with an error",
        pad + "// status (a refused login, a refused form, a refusal, an error page); the scenarios that open them expect it.",
        pad + "javascript: { mode: process.env.WEBSHIP_JS_ERROR_MODE || 'warn', levels: ['error'], ignore: 'status of (400|403|404|405|500)', beforeScenario: false, afterScenario: true },",
    ]
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    rows = [r.split('|') for r in registry.splitlines() if r.strip()]
    additions += [
        pad + "// The users registry: a handle a scenario reads, mapped to an account of the site (the default accounts:",
        pad + "// cmd-tools-yii-cli.sh --add-users). Override one with %s_<HANDLE>_USERNAME, _EMAIL and _PASSWORD." % prefix,
        pad + "users: {",
    ]
    for handle, mail, password in rows:
        env = '%s_%s' % (prefix, handle.upper())
        additions.append(pad + "  %s: { username: process.env.%s_USERNAME || '%s', email: process.env.%s_EMAIL || '%s', password: process.env.%s_PASSWORD || '%s' }," % (handle, env, handle, env, mail, env, password))
    additions.append(pad + "},")
    print('  cucumber.js: the users registry (%s)' % ', '.join(r[0] for r in rows))
if additions:
    src = src[:world.end()] + '\n' + '\n'.join(additions) + src[world.end():]

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the site's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the site (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the app yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/yii/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the pages, the login, the accounts in their roles and the countries" ;
  fi

  # The scenarios log in as the default accounts: make sure an app with the test app has them.
  if yii_is_installed "${project_path}" ; then
    if ( cd "${project_path}" && yii_write_accounts add > /dev/null 2>&1 ) ; then
      echo "  the default accounts are in the app (${users[*]})" ;
    else
      echo "  The default accounts could not be made: is the app running (ddev start in ${project_path})?" ;
    fi
  else
    echo "  ${PROJECT_NAME:-the app} has not the test app (built without --install): only the welcome and error page scenarios of tests/features/site.feature apply." ;
  fi
}
