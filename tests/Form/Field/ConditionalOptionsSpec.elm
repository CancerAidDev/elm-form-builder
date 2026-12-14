module Form.Field.ConditionalOptionsSpec exposing (suite)

import Expect
import Form.Field.Condition as Condition
import Form.Field.ConditionalOptions as ConditionalOptions
import Json.Decode as Decode
import Test


lookup : String -> Maybe String
lookup key =
    case key of
        "other" ->
            Just "x"

        "empty" ->
            Just ""

        _ ->
            Nothing


suite : Test.Test
suite =
    Test.describe "Condition and ConditionalOptions"
        [ Test.test "decodes a single condition without any/all" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "dependsOn": "other", "equals": "x" }"""
                    |> Expect.equal (Ok (Condition.Equals "other" "x"))
        , Test.test "decodes notEquals" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "dependsOn": "other", "notEquals": "x" }"""
                    |> Expect.equal (Ok (Condition.NotEquals "other" "x"))
        , Test.test "decodes nested any/all" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "any": [ { "all": [ { "dependsOn": "a", "equals": "1" } ] }, { "dependsOn": "b", "equals": "2" } ] }"""
                    |> Expect.equal (Ok (Condition.Any [ Condition.All [ Condition.Equals "a" "1" ], Condition.Equals "b" "2" ]))
        , Test.test "fails without dependsOn" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "equals": "x" }"""
                    |> Expect.err
        , Test.test "fails without equals/notEquals" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "dependsOn": "other" }"""
                    |> Expect.err
        , Test.test "equals matches the value" <|
            \_ -> Condition.evaluate lookup (Condition.Equals "other" "x") |> Expect.equal True
        , Test.test "equals does not match a different value or a missing field" <|
            \_ ->
                [ Condition.evaluate lookup (Condition.Equals "other" "y")
                , Condition.evaluate lookup (Condition.Equals "missing" "x")
                ]
                    |> Expect.equal [ False, False ]
        , Test.test "notEquals is true for a missing field" <|
            \_ -> Condition.evaluate lookup (Condition.NotEquals "missing" "x") |> Expect.equal True
        , Test.test "any and all" <|
            \_ ->
                [ Condition.evaluate lookup (Condition.Any [ Condition.Equals "other" "y", Condition.Equals "other" "x" ])
                , Condition.evaluate lookup (Condition.All [ Condition.Equals "other" "x", Condition.Equals "other" "y" ])
                ]
                    |> Expect.equal [ True, False ]
        , Test.test "resolve uses the first matching entry" <|
            \_ ->
                ConditionalOptions.resolve lookup
                    [ "base" ]
                    [ { when = Condition.Equals "other" "y", options = [ "no" ] }
                    , { when = Condition.Equals "other" "x", options = [ "first" ] }
                    , { when = Condition.Equals "other" "x", options = [ "second" ] }
                    ]
                    |> Expect.equal [ "first" ]
        , Test.test "resolve falls back to the base options" <|
            \_ ->
                ConditionalOptions.resolve lookup [ "base" ] [ { when = Condition.Equals "other" "y", options = [ "no" ] } ]
                    |> Expect.equal [ "base" ]
        , Test.test "decodes conditional options" <|
            \_ ->
                Decode.decodeString (ConditionalOptions.decoder Decode.string) """{ "when": { "dependsOn": "other", "equals": "x" }, "options": [ "c" ] }"""
                    |> Expect.equal (Ok { when = Condition.Equals "other" "x", options = [ "c" ] })
        ]
