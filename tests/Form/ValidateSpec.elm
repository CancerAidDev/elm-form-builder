module Form.ValidateSpec exposing (suite)

import Dict
import Expect
import Form.Field as Field
import Form.Field.FieldType as FieldType
import Form.Locale as Locale
import Form.Validate as Validate
import Test
import Time


suite : Test.Test
suite =
    Test.describe "Form.Validate"
        [ Test.describe "fieldErrorToMessage"
            [ Test.test "required message applies to an unticked consent checkbox" <|
                \_ ->
                    let
                        field =
                            Field.checkboxDefault
                                |> (\p -> { p | tipe = FieldType.CheckboxConsent, requiredMessage = Just "You must agree" })
                                |> Field.checkbox
                    in
                    Validate.validateField (Time.millisToPosix 0) Locale.enAU Dict.empty field
                        |> Result.mapError (Validate.fieldErrorToMessage Locale.enAU field)
                        |> Expect.equal (Err "You must agree")
            , Test.test "consent keeps the default message without a custom one" <|
                \_ ->
                    let
                        field =
                            Field.checkboxDefault
                                |> (\p -> { p | tipe = FieldType.CheckboxConsent })
                                |> Field.checkbox
                    in
                    Validate.validateField (Time.millisToPosix 0) Locale.enAU Dict.empty field
                        |> Result.mapError (Validate.fieldErrorToMessage Locale.enAU field)
                        |> Expect.equal (Err "Consent is required")
            ]
        ]
