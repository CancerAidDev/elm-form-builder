module Form.Field.RadioCardOptionSpec exposing (suite)

import Expect
import Form.Field.Condition as Condition
import Form.Field.RadioCardOption as RadioCardOption
import Json.Decode as Decode
import Test


suite : Test.Test
suite =
    Test.describe "Form.Field.RadioCardOption"
        [ Test.describe "decoder"
            [ Test.test "value and label only" <|
                \_ ->
                    Decode.decodeString RadioCardOption.decoder """{ "value": "a", "label": "A" }"""
                        |> Expect.equal
                            (Ok
                                { value = "a"
                                , label = "A"
                                , labelImage = Nothing
                                , description = Nothing
                                , backgroundImage = Nothing
                                , selectedBackgroundImage = Nothing
                                , variants = []
                                }
                            )
            , Test.test "all optional parts" <|
                \_ ->
                    Decode.decodeString RadioCardOption.decoder
                        """{ "value": "a", "label": "A", "labelImage": "l.png", "description": "D", "backgroundImage": "b.png", "selectedBackgroundImage": "s.png" }"""
                        |> Expect.equal
                            (Ok
                                { value = "a"
                                , label = "A"
                                , labelImage = Just "l.png"
                                , description = Just "D"
                                , backgroundImage = Just "b.png"
                                , selectedBackgroundImage = Just "s.png"
                                , variants = []
                                }
                            )
            , Test.test "missing label fails" <|
                \_ ->
                    Decode.decodeString RadioCardOption.decoder """{ "value": "a", "labelImage": "l.png" }"""
                        |> Result.toMaybe
                        |> Expect.equal Nothing
            , Test.test "missing value fails" <|
                \_ ->
                    Decode.decodeString RadioCardOption.decoder """{ "label": "A" }"""
                        |> Result.toMaybe
                        |> Expect.equal Nothing
            ]
        , Test.describe "variants"
            [ Test.test "decode with partial overrides" <|
                \_ ->
                    Decode.decodeString RadioCardOption.decoder
                        """{ "value": "a", "label": "A", "variants": [ { "when": { "field": "f", "equals": "x" }, "label": "A2", "description": "D2" } ] }"""
                        |> Result.map .variants
                        |> Expect.equal
                            (Ok
                                [ { when = Condition.Equals "f" "x"
                                  , label = Just "A2"
                                  , description = Just "D2"
                                  }
                                ]
                            )
            , Test.test "a variant without when fails" <|
                \_ ->
                    Decode.decodeString RadioCardOption.decoder """{ "value": "a", "label": "A", "variants": [ { "label": "A2" } ] }"""
                        |> Result.toMaybe
                        |> Expect.equal Nothing
            , Test.test "resolve overrides only the keys the variant sets and never the value" <|
                \_ ->
                    RadioCardOption.resolve (always (Just "x"))
                        { value = "a"
                        , label = "A"
                        , labelImage = Just "l.png"
                        , description = Just "D"
                        , backgroundImage = Nothing
                        , selectedBackgroundImage = Nothing
                        , variants =
                            [ { when = Condition.Equals "f" "x"
                              , label = Just "A2"
                              , description = Nothing
                              }
                            ]
                        }
                        |> (\o -> { value = o.value, label = o.label, labelImage = o.labelImage, description = o.description })
                        |> Expect.equal { value = "a", label = "A2", labelImage = Just "l.png", description = Just "D" }
            ]
        , Test.test "toOption keeps value and label" <|
            \_ ->
                RadioCardOption.toOption
                    { value = "a", label = "A", labelImage = Just "l.png", description = Nothing, backgroundImage = Nothing, selectedBackgroundImage = Nothing, variants = [] }
                    |> Expect.equal { value = "a", label = Just "A" }
        ]
