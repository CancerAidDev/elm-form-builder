module Form.Field.RadioCardOptionSpec exposing (suite)

import Expect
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
                                , labelImg = Nothing
                                , description = Nothing
                                , backgroundImage = Nothing
                                , selectedBackgroundImage = Nothing
                                }
                            )
            , Test.test "all optional parts" <|
                \_ ->
                    Decode.decodeString RadioCardOption.decoder
                        """{ "value": "a", "label": "A", "labelImg": "l.png", "description": "D", "backgroundImage": "b.png", "selectedBackgroundImage": "s.png" }"""
                        |> Expect.equal
                            (Ok
                                { value = "a"
                                , label = "A"
                                , labelImg = Just "l.png"
                                , description = Just "D"
                                , backgroundImage = Just "b.png"
                                , selectedBackgroundImage = Just "s.png"
                                }
                            )
            , Test.test "missing label fails" <|
                \_ ->
                    Decode.decodeString RadioCardOption.decoder """{ "value": "a", "labelImg": "l.png" }"""
                        |> Result.toMaybe
                        |> Expect.equal Nothing
            , Test.test "missing value fails" <|
                \_ ->
                    Decode.decodeString RadioCardOption.decoder """{ "label": "A" }"""
                        |> Result.toMaybe
                        |> Expect.equal Nothing
            ]
        , Test.test "toOption keeps value and label" <|
            \_ ->
                RadioCardOption.toOption
                    { value = "a", label = "A", labelImg = Just "l.png", description = Nothing, backgroundImage = Nothing, selectedBackgroundImage = Nothing }
                    |> Expect.equal { value = "a", label = Just "A" }
        ]
