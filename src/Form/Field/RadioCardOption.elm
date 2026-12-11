module Form.Field.RadioCardOption exposing (RadioCardOption, decoder, toOption)

{-| Option of a radio card field.

JSON keys:

  - `value`, `label`: required
  - `labelImg`: image shown instead of the label text (the label is its alt text)
  - `description`: text under the label
  - `backgroundImage`: image behind the card
  - `selectedBackgroundImage`: replaces `backgroundImage` when selected. If missing, the selected colour is overlaid on `backgroundImage`.


# Option

@docs RadioCardOption, decoder, toOption

-}

import Form.Field.Option as Option
import Json.Decode as Decode
import Json.Decode.Pipeline as DecodePipeline


{-| -}
type alias RadioCardOption =
    { value : String
    , label : String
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


{-| -}
toOption : RadioCardOption -> Option.Option
toOption { value, label } =
    { value = value, label = Just label }
