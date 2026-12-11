# elm-form-builder

Form widgets and validation used for internal projects.

HTML elements are styled using [Bulma](https://bulma.io).

## Layout and spacing

[`src/form.css`](src/form.css) defines the layout the form views expect. An Elm package cannot ship CSS, so
it is not imported by consumers. Instead, **each consumer owns its styling: copy this file into your own
stylesheet (or replicate it) and follow the same structure**, changing the values to suit your app. It must be
applied after Bulma, and every rule is scoped to `.form-container` so it does not affect content outside the form.

- Desktop (> 768px): `.form-container` is a 2 column grid and each `.form-input` is a subgrid, so label, input
  and help text rows line up across fields side by side. Mobile (<= 768px): flex columns.
- Spacing is set with variables at the top of the file: `--form-gap-fields` (32px between fields),
  `--form-gap-inline` (6px between label, input and helper/error text), `--form-gap-options` (16px between
  radios, radio cards, grouped checkboxes and the "none of these apply" option) and `--form-gap-control`.
  Change these to use different spacing in your app.
- Default margins on `p`, `label`, `ul` and `ol` inside the form are reset; the views do not use Bulma
  spacing utility classes (`mt-*`, `mx-*`, ...) for field layout.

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
