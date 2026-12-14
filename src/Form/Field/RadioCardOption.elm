module Form.Field.RadioCardOption exposing (RadioCardOption, Variant, decoder, resolve, toOption)

{-| Option of a radio card field.

JSON keys:

  - `value`, `label`: required
  - `labelImg`: image shown instead of the label text (the label is its alt text)
  - `description`: text under the label
  - `backgroundImage`: image behind the card
  - `selectedBackgroundImage`: replaces `backgroundImage` when selected. If missing, the selected colour is overlaid on `backgroundImage`.
  - `variants`: content replacing the above when a `when` condition on another field is met (first match wins)


# Option

@docs RadioCardOption, Variant, decoder, resolve, toOption

-}

import Form.Field.Condition as Condition
import Form.Field.Option as Option
import Json.Decode as Decode
import Json.Decode.Pipeline as DecodePipeline
import Maybe.Extra as MaybeExtra


{-| -}
type alias RadioCardOption =
    { value : String
    , label : String
    , labelImg : Maybe String
    , description : Maybe String
    , backgroundImage : Maybe String
    , selectedBackgroundImage : Maybe String
    , variants : List Variant
    }


{-| -}
type alias Variant =
    { when : Condition.Condition
    , label : Maybe String
    , labelImg : Maybe String
    , description : Maybe String
    , backgroundImage : Maybe String
    , selectedBackgroundImage : Maybe String
    }


{-| -}
decoder : Decode.Decoder RadioCardOption
decoder =
    Decode.succeed RadioCardOption
        |> DecodePipeline.required "value" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelImg" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "description" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "backgroundImage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "selectedBackgroundImage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "variants" (Decode.list variantDecoder) []


variantDecoder : Decode.Decoder Variant
variantDecoder =
    Decode.succeed Variant
        |> DecodePipeline.required "when" Condition.decoder
        |> DecodePipeline.optional "label" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "labelImg" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "description" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "backgroundImage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "selectedBackgroundImage" (Decode.map Just Decode.string) Nothing


{-| The option with its first matching variant applied.
-}
resolve : (String -> Maybe String) -> RadioCardOption -> RadioCardOption
resolve lookup option =
    case List.filter (.when >> Condition.evaluate lookup) option.variants |> List.head of
        Just variant ->
            { option
                | label = Maybe.withDefault option.label variant.label
                , labelImg = MaybeExtra.or variant.labelImg option.labelImg
                , description = MaybeExtra.or variant.description option.description
                , backgroundImage = MaybeExtra.or variant.backgroundImage option.backgroundImage
                , selectedBackgroundImage = MaybeExtra.or variant.selectedBackgroundImage option.selectedBackgroundImage
            }

        Nothing ->
            option


{-| -}
toOption : RadioCardOption -> Option.Option
toOption { value, label } =
    { value = value, label = Just label }
