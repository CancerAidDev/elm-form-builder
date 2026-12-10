module Form.FieldSpec exposing (suite)

import Expect
import Form.Field as Field
import Form.Field.Direction as Direction
import Form.Field.GroupCheckboxType as GroupCheckboxType
import Form.Field.Required as Required
import Form.Field.Width as Width
import Fuzz
import Json.Encode as Encode
import Test


suite : Test.Test
suite =
    Test.describe "Form.updateStringValue"
        [ Test.fuzz2 Fuzz.string Fuzz.string "Update StringField " <|
            \initialString updateString ->
                let
                    field =
                        Field.textDefault
                            |> Field.setWidth Width.HalfSize
                            |> Field.setValue initialString
                            |> Field.text
                in
                Field.updateStringValue updateString field
                    |> Expect.equal
                        (Field.textDefault
                            |> Field.setWidth Width.HalfSize
                            |> Field.setValue updateString
                            |> Field.text
                        )
        , Test.test "Update checkbox group only changes the named checkbox" <|
            \_ ->
                let
                    checkboxGroupDefault =
                        Field.checkboxGroupDefault

                    group =
                        Field.checkboxGroup
                            { checkboxGroupDefault
                                | checkboxes =
                                    [ { key = "a", label = "A", required = Required.Yes, tipe = Nothing, value = False }
                                    , { key = "b", label = "B", required = Required.No, tipe = Nothing, value = False }
                                    ]
                            }
                in
                Field.updateCheckboxGroupValue "b" True group
                    |> Field.encode
                    |> Encode.encode 0
                    |> Expect.equal "{\"a\":false,\"b\":true}"
        , Test.test "getCheckboxGroupTypes returns the types set on members" <|
            \_ ->
                let
                    base =
                        Field.checkboxGroupDefault

                    member key tipe =
                        { key = key, label = key, required = Required.No, tipe = tipe, value = False }
                in
                Field.checkboxGroup
                    { base
                        | checkboxes =
                            [ member "a" (Just GroupCheckboxType.DataCollection)
                            , member "b" Nothing
                            , member "c" (Just GroupCheckboxType.PrivacyPolicy)
                            ]
                    }
                    |> Field.getCheckboxGroupTypes
                    |> Expect.equal [ GroupCheckboxType.DataCollection, GroupCheckboxType.PrivacyPolicy ]
        , Test.test "getCheckboxGroupTypes is empty for other fields" <|
            \_ ->
                Field.getCheckboxGroupTypes (Field.checkbox Field.checkboxDefault)
                    |> Expect.equal []
        , Test.fuzz2 Fuzz.string Fuzz.string "Update Radio " <|
            \option1 option2 ->
                let
                    field =
                        Field.radioDefault
                            |> Field.setValue option1
                            |> Field.setWidth Width.HalfSize
                            |> Field.setDirection Direction.Row
                            |> Field.radio
                                [ { label = Nothing, value = option1 }
                                , { label = Nothing, value = option2 }
                                ]
                in
                Field.updateStringValue option2 field
                    |> Expect.equal
                        (Field.radioDefault
                            |> Field.setValue option2
                            |> Field.setWidth Width.HalfSize
                            |> Field.setDirection Direction.Row
                            |> Field.radio
                                [ { label = Nothing, value = option1 }
                                , { label = Nothing, value = option2 }
                                ]
                        )
        , Test.fuzz Fuzz.int "updateIntegerValue LinearScaleField" <|
            \v ->
                Field.linearScaleDefault
                    |> Field.linearScale
                    |> Field.updateIntegerValue (String.fromInt v)
                    |> Field.getIntegerValue
                    |> Expect.equal (Just v)
        , Test.fuzz2 Fuzz.string Fuzz.string "Maybe Update Radio " <|
            \option1 option2 ->
                let
                    field =
                        Field.radioDefault
                            |> Field.setWidth Width.HalfSize
                            |> Field.setValue option1
                            |> Field.setDirection Direction.Row
                            |> Field.radio
                                [ { label = Nothing, value = option1 }
                                , { label = Nothing, value = option2 }
                                ]
                in
                Field.maybeUpdateStringValue (Just option2) field
                    |> Expect.equal
                        (Field.radioDefault
                            |> Field.setWidth Width.HalfSize
                            |> Field.setValue option2
                            |> Field.setDirection Direction.Row
                            |> Field.radio
                                [ { label = Nothing, value = option1 }
                                , { label = Nothing, value = option2 }
                                ]
                        )
        ]
