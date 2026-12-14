module Form.Field.Condition exposing (Condition(..), decoder, evaluate)

{-| A condition on the string value of another field.

JSON, either a single condition or `any` / `all` of conditions (nestable):

  - `{ "dependsOn": "otherField", "equals": "x" }`
  - `{ "dependsOn": "otherField", "notEquals": "x" }`
  - `{ "any": [ ... ] }`
  - `{ "all": [ ... ] }`

`dependsOn` and `equals` / `notEquals` are required.

Only string values are compared. This is generic, so it can be reused by any field that needs a condition.


# Condition

@docs Condition, decoder, evaluate

-}

import Json.Decode as Decode


{-| `Equals key value`, `NotEquals key value`: `key` is the field depended on.
-}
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
        , Decode.map2 Equals (Decode.field "dependsOn" Decode.string) (Decode.field "equals" Decode.string)
        , Decode.map2 NotEquals (Decode.field "dependsOn" Decode.string) (Decode.field "notEquals" Decode.string)
        ]


{-| Evaluate using a lookup of field key to its string value.
A field with no value never equals anything, so `Equals` is False and `NotEquals` is True.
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
