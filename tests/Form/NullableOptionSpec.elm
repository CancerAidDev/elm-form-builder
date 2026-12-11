module Form.NullableOptionSpec exposing (suite)

import Dict
import Expect
import Form.Field as Field
import Form.Fields as Fields
import Form.Locale as Locale
import Form.Validate as Validate
import Json.Decode as Decode
import Json.Encode as Encode
import Test
import Time


fieldsJson : String -> String -> String
fieldsJson type_ required =
    """[
      { "type": \"""" ++ type_ ++ """", "required": """ ++ required ++ """, "key": "f", "label": "F", "width": "100%",
        "nullableOptionLabel": "None of these apply" }
    ]"""


decodeFields : String -> Fields.Fields
decodeFields json =
    Decode.decodeString (Fields.decoder (Time.millisToPosix 0)) json
        |> Result.withDefault Dict.empty


textRequired : Fields.Fields
textRequired =
    decodeFields (fieldsJson "text" "true")


valueOf : Fields.Fields -> Maybe String
valueOf =
    Dict.get "f" >> Maybe.andThen Field.getStringValue


placeholderOf : Fields.Fields -> Maybe String
placeholderOf fields =
    case Dict.get "f" fields of
        Just (Field.StringField_ (Field.SimpleField props)) ->
            Just props.placeholder

        _ ->
            Nothing


select : Fields.Fields -> Fields.Fields
select =
    Fields.updateStringField "f" Field.nullableOptionValue


suite : Test.Test
suite =
    Test.describe "Nullable option on simple fields"
        [ Test.test "decodes the label" <|
            \_ ->
                case Dict.get "f" textRequired of
                    Just (Field.StringField_ (Field.SimpleField props)) ->
                        Expect.equal (Just "None of these apply") props.nullableOptionLabel

                    _ ->
                        Expect.fail "expected a simple field"
        , Test.test "selecting it stores the sentinel null value, typing replaces it" <|
            \_ ->
                textRequired
                    |> select
                    |> Fields.updateStringField "f" "hello"
                    |> valueOf
                    |> Expect.equal (Just "hello")
        , Test.test "required field is invalid when empty" <|
            \_ ->
                Validate.isValid (Time.millisToPosix 0) Locale.enAU textRequired |> Expect.equal False
        , Test.test "required field is valid when the option is selected" <|
            \_ ->
                select textRequired |> Validate.isValid (Time.millisToPosix 0) Locale.enAU |> Expect.equal True
        , Test.test "format validators skip the sentinel null value" <|
            \_ ->
                decodeFields (fieldsJson "email" "true")
                    |> select
                    |> Validate.isValid (Time.millisToPosix 0) Locale.enAU
                    |> Expect.equal True
        , Test.test "phone formatting leaves the sentinel null value alone" <|
            \_ ->
                decodeFields (fieldsJson "phone" "true")
                    |> select
                    |> Validate.validate (Time.millisToPosix 0) Locale.enAU
                    |> Maybe.andThen (Dict.get "f")
                    |> Maybe.andThen Field.getStringValue
                    |> Expect.equal (Just Field.nullableOptionValue)
        , Test.test "submits null when the option is selected" <|
            \_ ->
                select textRequired
                    |> Fields.encode
                    |> Dict.get "f"
                    |> Expect.equal (Just Encode.null)
        , Test.test "no label means no option configured" <|
            \_ ->
                case Dict.get "f" (decodeFields """[{ "type": "text", "required": true, "key": "f", "label": "F", "width": "100%" }]""") of
                    Just (Field.StringField_ (Field.SimpleField props)) ->
                        Expect.equal Nothing props.nullableOptionLabel

                    _ ->
                        Expect.fail "expected a simple field"
        , Test.describe "placeholder"
            [ Test.test "decodes on a text area" <|
                \_ ->
                    placeholderOf (decodeFields """[{ "type": "textarea", "required": false, "key": "f", "label": "F", "width": "100%", "placeholder": "Type here" }]""")
                        |> Expect.equal (Just "Type here")
            , Test.test "decodes on an email field" <|
                \_ ->
                    placeholderOf (decodeFields """[{ "type": "email", "required": false, "key": "f", "label": "F", "width": "100%", "placeholder": "a@b.c" }]""")
                        |> Expect.equal (Just "a@b.c")
            , Test.test "defaults to empty" <|
                \_ ->
                    placeholderOf (decodeFields """[{ "type": "textarea", "required": false, "key": "f", "label": "F", "width": "100%" }]""")
                        |> Expect.equal (Just "")
            , Test.test "is not part of the value" <|
                \_ ->
                    decodeFields """[{ "type": "textarea", "required": false, "key": "f", "label": "F", "width": "100%", "placeholder": "Type here" }]"""
                        |> valueOf
                        |> Expect.equal (Just "")
            ]
        ]
