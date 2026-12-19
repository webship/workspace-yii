Feature: The app answers, its accounts log in, and the test app works
  As the owner of the app
  I want the framework's pages, the login, each default account and the country pages to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The accounts are the default ones (cmd-tools-yii-cli.sh --add-users); a scenario logs in by a handle of the
  # users registry in cucumber.js, so no password is written here. It passes on an app built with --install
  # --add-users (the test app of the step pack, in production mode).

  @critical
  Scenario: The home address shows the welcome page, without the debug toolbar
    Given I am an anonymous user
    When I go to the homepage
    Then I should see the welcome page
    And I should not see the debug toolbar

  @js-off
  Scenario: An unknown address shows the 404 error page, an error the 500 error page without debug information
    Given I am an anonymous user
    When I go to "/no-such-page-of-the-app"
    Then I should see the 404 error page
    When I go to "/webship-test/error"
    Then I should see the 500 error page
    And the page should not show debug information

  Scenario: An editor logs in through the form and out again
    When I log in as "editor" with the login form
    Then I should be logged in as "editor"
    When I log out
    Then I should not be logged in

  Scenario Outline: Each default account logs in
    Given I am a logged in user with the "<user>" user
    Then I should be logged in as "<user>"

    Examples:
      | user          |
      | administrator |
      | editor        |
      | viewer        |

  @js-off
  Scenario: A wrong password is refused
    When I log in with the username "viewer" and the password "not-the-right-one"
    Then the "Your Password" field should show the error "Incorrect username or password."
    And I should not be logged in

  @js-off
  Scenario: Each account opens what its role allows
    Then the access to "/country/create" should be:
      | account       | access  |
      | visitor       | login   |
      | viewer        | denied  |
      | editor        | allowed |
      | administrator | allowed |

  Scenario: A viewer reads the countries in pages
    Given I am a logged in user with the "viewer" user
    When I go to "/country"
    Then the list should show items 1-5 of 12
    And the list should have 3 pages
    And the list should have a row with "United States"
