module Form.Validate.CheckboxGroupSpec exposing (suite)

import Dict
import Expect
import Form.Field as Field
import Form.Field.FieldType as FieldType
import Form.Field.Required as Required
import Form.Locale as Locale
import Form.Validate as Validate
import Test
import Time


group : Maybe String -> List ( Required.IsRequired, Bool ) -> Field.Field
group requiredMessage members =
    Field.checkboxGroup
        { width = Field.checkboxGroupDefault.width
        , enabledBy = Nothing
        , order = 0
        , disabled = False
        , hidden = False
        , unhiddenBy = Nothing
        , helperText = Nothing
        , requiredMessage = requiredMessage
        , checkboxes =
            List.indexedMap
                (\index ( required, value ) ->
                    { key = "c" ++ String.fromInt index, label = "Checkbox", required = required, tipe = Nothing, value = value }
                )
                members
        }


checkboxDefault : Field.CheckboxFieldProperties
checkboxDefault =
    Field.checkboxDefault


validate : Field.Field -> Result Validate.Error Field.Field
validate =
    Validate.validateField (Time.millisToPosix 0) Locale.enAU Dict.empty


message : Field.Field -> Maybe String
message field =
    case validate field of
        Ok _ ->
            Nothing

        Err error ->
            Just (Validate.errorToMessage Locale.enAU error)


suite : Test.Test
suite =
    Test.describe "Form.Validate.CheckboxGroup"
        [ Test.test "valid when every required checkbox is checked" <|
            \_ ->
                group Nothing [ ( Required.Yes, True ), ( Required.No, False ) ]
                    |> validate
                    |> Expect.ok
        , Test.test "valid when no checkbox is required" <|
            \_ ->
                group Nothing [ ( Required.No, False ), ( Required.No, False ) ]
                    |> validate
                    |> Expect.ok
        , Test.test "invalid when a required checkbox is unchecked" <|
            \_ ->
                group Nothing [ ( Required.Yes, False ), ( Required.No, True ) ]
                    |> validate
                    |> Expect.err
        , Test.test "several failing checkboxes collapse into one error with the default message" <|
            \_ ->
                group Nothing [ ( Required.Yes, False ), ( Required.Yes, False ), ( Required.Yes, False ) ]
                    |> validate
                    |> Result.mapError (Validate.errorToMessage Locale.enAU)
                    |> Expect.equal (Err "Field is required")
        , Test.test "uses the custom message when configured" <|
            \_ ->
                group (Just "Please accept everything") [ ( Required.Yes, False ), ( Required.Yes, False ) ]
                    |> message
                    |> Expect.equal (Just "Please accept everything")
        , Test.test "standalone checkbox is not required to be checked" <|
            \_ ->
                Field.checkbox { checkboxDefault | required = Required.Yes }
                    |> validate
                    |> Expect.ok
        , Test.test "standalone consent checkbox still requires consent" <|
            \_ ->
                Field.checkbox { checkboxDefault | tipe = FieldType.CheckboxConsent }
                    |> validate
                    |> Expect.err
        ]
