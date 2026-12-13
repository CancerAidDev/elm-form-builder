module Form.Validate.StringFieldSpec exposing (suite)

import Expect
import Form.Field as Field
import Form.Field.FieldType
import Form.Field.Required as IsRequired
import Form.Locale as Locale
import Form.Validate.HelperSpec as HelperSpec
import Form.Validate.StringField as StringField
import Form.Validate.Types as Types
import Fuzz
import Test


suite : Test.Test
suite =
    Test.describe "Form.Validate.StringField"
        [ Test.describe "errorToMessage"
            [ Test.fuzz (Fuzz.intRange 20 29) "en-NZ mobile errors 20-29 - too short" <|
                \startPhoneNumber ->
                    let
                        startPhoneNumberStr =
                            String.fromInt startPhoneNumber

                        phoneNumber =
                            HelperSpec.simpleField Form.Field.FieldType.Phone { required = IsRequired.Yes, value = startPhoneNumberStr ++ " 000" }
                    in
                    StringField.errorToMessage Locale.enNZ phoneNumber Types.InvalidMobilePhoneNumber |> Expect.equal ("Invalid mobile number (example: " ++ startPhoneNumberStr ++ " XXX XXX[XX])")
            , Test.test "en-NZ mobile too short - default prefix 20 - too short - not even a prefix" <|
                \_ ->
                    let
                        phoneNumber =
                            HelperSpec.simpleField Form.Field.FieldType.Phone { required = IsRequired.Yes, value = "1" }
                    in
                    StringField.errorToMessage Locale.enNZ phoneNumber Types.InvalidMobilePhoneNumber |> Expect.equal "Invalid mobile number (example: 2X XXX XXX[XX])"
            , Test.test "en-NZ mobile too short - default prefix 20 - wrong prefix" <|
                \_ ->
                    let
                        phoneNumber =
                            HelperSpec.simpleField Form.Field.FieldType.Phone { required = IsRequired.Yes, value = "31 123" }
                    in
                    StringField.errorToMessage Locale.enNZ phoneNumber Types.InvalidMobilePhoneNumber |> Expect.equal "Invalid mobile number (example: 2X XXX XXX[XX])"
            , Test.test "en-AU incorrect number" <|
                \_ ->
                    let
                        phoneNumber =
                            HelperSpec.simpleField Form.Field.FieldType.Phone { required = IsRequired.Yes, value = "400" }
                    in
                    StringField.errorToMessage Locale.enAU phoneNumber Types.InvalidMobilePhoneNumber |> Expect.equal "Invalid mobile number (example: 4XX XXX XXX)"
            , Test.test "en-US incorrect number" <|
                \_ ->
                    let
                        phoneNumber =
                            HelperSpec.simpleField Form.Field.FieldType.Phone { required = IsRequired.Yes, value = "212 3" }
                    in
                    StringField.errorToMessage Locale.enUS phoneNumber Types.InvalidMobilePhoneNumber |> Expect.equal "Invalid mobile number (example: 212 2XX XXXX)"
            ]
        , Test.describe "custom messages"
            [ Test.test "required falls back to the default" <|
                \_ ->
                    StringField.errorToMessage Locale.enAU (emailWith "") Types.RequiredError
                        |> Expect.equal "Field is required"
            , Test.test "required uses the custom required message" <|
                \_ ->
                    StringField.errorToMessage Locale.enAU (setRequired "Please add an email" (emailWith "")) Types.RequiredError
                        |> Expect.equal "Please add an email"
            , Test.test "invalid falls back to the default" <|
                \_ ->
                    StringField.errorToMessage Locale.enAU (emailWith "x") Types.InvalidEmail
                        |> Expect.equal "Invalid email address"
            , Test.test "invalid uses the custom invalid message" <|
                \_ ->
                    StringField.errorToMessage Locale.enAU (setInvalid "That is not an email" (emailWith "x")) Types.InvalidEmail
                        |> Expect.equal "That is not an email"
            , Test.test "the custom invalid message does not replace the required message" <|
                \_ ->
                    StringField.errorToMessage Locale.enAU (setInvalid "That is not an email" (emailWith "")) Types.RequiredError
                        |> Expect.equal "Field is required"
            , Test.test "regex messages are never replaced" <|
                \_ ->
                    StringField.errorToMessage Locale.enAU (setInvalid "Custom" (emailWith "x")) (Types.RegexIncongruence "Regex says no")
                        |> Expect.equal "Regex says no"
            ]
        ]


emailWith : String -> Field.StringField
emailWith value =
    Field.SimpleField { emailDefault | required = IsRequired.Yes, value = value, tipe = Form.Field.FieldType.Email }


emailDefault : Field.SimpleFieldProperties
emailDefault =
    Field.emailDefault


setRequired : String -> Field.StringField -> Field.StringField
setRequired text field =
    case field of
        Field.SimpleField p ->
            Field.SimpleField { p | requiredMessage = Just text }

        other ->
            other


setInvalid : String -> Field.StringField -> Field.StringField
setInvalid text field =
    case field of
        Field.SimpleField p ->
            Field.SimpleField { p | invalidMessage = Just text }

        other ->
            other
