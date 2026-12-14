module Form.Field.Condition exposing (Condition(..), decoder, evaluate)

{-| A condition on the string value of another field, e.g. `{ "field": "otherField", "equals": "x" }`.

Also `notEquals`, and `any` / `all` of nested conditions. Generic, so any field or option can reuse it.


# Condition

@docs Condition, decoder, evaluate

-}

import Json.Decode as Decode


{-| -}
type Condition
    = Equals String String
    | NotEquals String String
    | Any (List Condition)
    | All (List Condition)


{-| -}
decoder : Decode.Decoder Condition
decoder =
    Decode.oneOf
        [ Decode.field "any" (Decode.list (Decode.lazy (\_ -> decoder))) |> Decode.map Any
        , Decode.field "all" (Decode.list (Decode.lazy (\_ -> decoder))) |> Decode.map All
        , Decode.map2 Equals (Decode.field "field" Decode.string) (Decode.field "equals" Decode.string)
        , Decode.map2 NotEquals (Decode.field "field" Decode.string) (Decode.field "notEquals" Decode.string)
        ]


{-| A field with no value never equals anything.
-}
evaluate : (String -> Maybe String) -> Condition -> Bool
evaluate lookup condition =
    case condition of
        Equals key expected ->
            lookup key == Just expected

        NotEquals key expected ->
            lookup key /= Just expected

        Any conditions ->
            List.any (evaluate lookup) conditions

        All conditions ->
            List.all (evaluate lookup) conditions
