module Form.Field.ConditionalOptions exposing (ConditionalOptions, decoder, resolve)

{-| Options that replace a field's base options when a condition on another field is met.

Generic over the option type, so any field with an `options` property can adopt it
(currently only used by the radio card field).

JSON: `{ "when": <condition>, "options": [ ... ] }`


# Conditional options

@docs ConditionalOptions, decoder, resolve

-}

import Form.Field.Condition as Condition
import Json.Decode as Decode


{-| -}
type alias ConditionalOptions a =
    { when : Condition.Condition
    , options : List a
    }


{-| -}
decoder : Decode.Decoder a -> Decode.Decoder (ConditionalOptions a)
decoder optionDecoder =
    Decode.map2 ConditionalOptions
        (Decode.field "when" Condition.decoder)
        (Decode.field "options" (Decode.list optionDecoder))


{-| The options of the first entry whose condition is met, otherwise the base options.
-}
resolve : (String -> Maybe String) -> List a -> List (ConditionalOptions a) -> List a
resolve lookup baseOptions conditionalOptions =
    conditionalOptions
        |> List.filter (.when >> Condition.evaluate lookup)
        |> List.head
        |> Maybe.map .options
        |> Maybe.withDefault baseOptions
