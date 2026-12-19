---
name: yii-scenarios
description: Write webship-js scenarios for an app of the Yii framework in the Webship Workspace from phrases that exist — the Yii step pack's steps by area (the login form and its refusals, remember me and a session that ends, roles and permissions, the welcome, error and debug pages and the debug toolbar, the errors a form prints under a field, flash messages, security tokens and a forged form, the lists the code generator makes with their pages, sorting, filters and row links, a record's details, the browser's question before a deletion), the handles of the users registry, the traps found on a real app, and three features that pass on an app built with the test app and the default accounts. Use when writing or fixing a scenario for a Yii app, choosing a step for a page, a form or a list, or turning a manual check of a role or a form into a feature.
---

# yii-scenarios

Scenarios for an app built with the Yii plugin (`bash cmd-yii-project.sh <site> --install --add-users`, the official
basic application template with the test app of the step pack) in a container-based workspace (DDEV by default),
tested with webship-js and `@webship-js/yii-steps` once `bash cmd-tools-testing.sh <site>` set the project up. Every
phrase below exists in the pack or in webship-js; a scenario names no platform.

## The accounts

Log in by a handle of the users registry in `cucumber.js`: `administrator` (add, update, delete countries), `editor`
(add, update) and `viewer` (read). Never write a password; never create or delete an account in a suite.

## The session

```gherkin
Given I am a logged in user with the "editor" user
When I log in as "viewer" with the login form
When I log in as "editor" with the login form and ask to be remembered
When I log in with the username "viewer" and the password "wrong-password"
Then the "Your Password" field should show the error "Incorrect username or password."
Then I should be logged in as "editor"
Then I should be logged in
Then I should not see the login form
When my session expires
When I log out
```

The login form is at `/site/login`; its labels are "Your Username" and "Your Password", its button "Login". The
navigation names the signed-in account on its "Logout (editor)" link.

## Roles and permissions

```gherkin
Then I should not have access to "/country/create"
Then the access to "/country/update?code=AU" should be:
  | account       | access  |
  | visitor       | login   |
  | viewer        | denied  |
  | editor        | allowed |
```

## The framework's pages

```gherkin
Then I should see the welcome page
Then I should see the 404 error page
Then the page should not show debug information
Then I should not see the debug toolbar
Then the debug page should name the exception "RuntimeException"
```

The debug page and the toolbar exist only in development mode (`cmd-tools-yii-cli.sh <site> --mode development`):
tag such scenarios `@development`.

## Forms and messages

```gherkin
When I click the "Save" button
Then the "Name" field should show the error "Name cannot be blank."
And the "Population" field should not show an error
Then I should see the success message "Country added: Webship test country"
When the security token of the form expires
Then the form should be refused as a forged request
When a page of another site sends the login form of "administrator" to "/site/login"
```

## Lists

```gherkin
Then the list should show items 1-5 of 12
Then the list should have 3 pages
When I go to the next page of the list
When I sort the list by "Name"
Then the list should be sorted by "Name" in ascending order
When I filter the list by "Name" with "an"
Then the list should show no results
Then the list should have a row with "Japan"
When I click "View" for the "Japan" row of the list
Then the "Name" of the record should be "Japan"
When I click "Delete" for the "Webship test country" row of the list
Then I should be asked to confirm "Are you sure you want to delete this item?"
When I confirm the deletion
Given the list at "/country" has no row with "Webship test country"
```

## Traps found on a real app

- The forms check most rules in the browser before anything is sent: a field's error shows at once and the page does
  not change. A rule the browser cannot check (a code already taken) comes back from the server with HTTP 200.
- The "Delete" link asks the browser's own question (`confirm()`); "I click "Delete" for the … row" leaves it
  unanswered, "I confirm the deletion" clicks again and answers OK.
- The "Remember Me" box is ticked by default on the template's form; the pack's login steps untick it unless a
  scenario asks to be remembered.
- A refusal answers HTTP 403 "You are not allowed to perform this action.", a forged form HTTP 400 "Unable to verify
  your data submission.": the browser logs "Failed to load resource" for them, so tag such scenarios `@js-off`.
- The list holds five countries to a page in the order of the table; a country a scenario adds may land on any page.
  Codes are two letters (the field takes no more).

## Examples

Three features that pass on an app built with `--install --add-users`: `examples/session.feature`,
`examples/access.feature` and `examples/countries.feature`.

Copy them into `tests/features/` of a project of an app built with `--install --add-users` and run them:

```bash
bash cmd-tools-testing.sh <site> --run --path tests/features/session.feature
```

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For Yii.** Start with `ch10-authentication-authorization.md` (logins, refusals and what each role may do),
  `ch06-form-testing-recipes.md` (the fields, errors and buttons of a form) and `ch07-waiting-dynamic-content.md`
  (waiting on the app's own signals, never on the clock).
