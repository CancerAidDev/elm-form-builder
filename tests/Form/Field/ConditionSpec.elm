module Form.Field.ConditionSpec exposing (suite)

import Expect
import Form.Field.Condition as Condition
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
    Test.describe "Form.Field.Condition"
        [ Test.test "decodes a single condition without any/all" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "field": "other", "equals": "x" }"""
                    |> Expect.equal (Ok (Condition.Equals "other" "x"))
        , Test.test "decodes notEquals" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "field": "other", "notEquals": "x" }"""
                    |> Expect.equal (Ok (Condition.NotEquals "other" "x"))
        , Test.test "decodes nested any/all" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "any": [ { "all": [ { "field": "a", "equals": "1" } ] }, { "field": "b", "equals": "2" } ] }"""
                    |> Expect.equal (Ok (Condition.Any [ Condition.All [ Condition.Equals "a" "1" ], Condition.Equals "b" "2" ]))
        , Test.test "fails without field" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "equals": "x" }"""
                    |> Expect.err
        , Test.test "fails without equals/notEquals" <|
            \_ ->
                Decode.decodeString Condition.decoder """{ "field": "other" }"""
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
        ]
