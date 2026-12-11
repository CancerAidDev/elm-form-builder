# elm-form-builder

Form widgets and validation used for internal projects.

HTML elements are styled using [Bulma](https://bulma.io).

## Layout and spacing

An Elm package cannot ship CSS, so copy [`src/form.css`](src/form.css) into your app's stylesheet (after
Bulma) and change the variables at the top to set your spacing. Rules are scoped to `.form-container`.

- **Copy as is** (variables, layout, spacing): only change the variables.
- **Example** (errors/disabled, radio cards): one way to style these; adapt to your design. Radio cards are only
  needed if you use them.
- Desktop: 2 column grid with subgrid rows so side-by-side fields align. Mobile (<= 768px): single column.
- Views do not use Bulma spacing utilities (`mt-*`, `mx-*`, ...) for field layout. This allows individual apps to define the layout required.

Currently supports the following form elements:

- Age
- Checkbox
- Date
- Email
- Phone
- Radio
- Radio card
- Select
- Text

## Examples

We recommend checking out the [examples] ([code]) to get a feel for how it works.

[examples]: https://canceraiddev.github.io/elm-form-builder/
[code]: https://github.com/canceraiddev/elm-form-builder/tree/main/examples

Run the following commands to test out the examples locally:

```
yarn install
yarn start
```

## Setup

```
yarn install
```

## CI

```
yarn elm-format --validate src tests
yarn elm-review
yarn elm-test-rs
yarn elm make
```

## Doing a release

When your changes are ready to go (merged into main) it's time to do a release.

1. elm bump: `yarn run elm bump`. Fix any issues this finds and accept recommended version suggestion.
2. Check elm publish works: `yarn run elm publish`. It will fail when it gets to the github tag stage but might show some other suggestions / issues.
3. Update the example site: `yarn build:pages`.
4. Create a branch (possibly with your new changes) and push to github. Create a PR and have it reviewed before merging.
5. Once branch merged, checkout main (so you not on your branch anymore).
6. Create a tag with the appropriate version (eg. 4.0.0) on github. Running `yarn run elm publish` will give you the commands to run. For the description, try to add something meaningful like "added nullable option to required".
7. Run elm publish for real.

It should take about 20 minutes for the updated package to be live on elm packages, but you can use the new version in your repos straight away.
