module Form.Validate.StringField exposing
    ( validate
    , errorToMessage
    )

{-| Validate a localised StringField and produce a localised error message.


# Validate

@docs validate


# Error Messages

@docs errorToMessage

-}

import Form.Field as Field
import Form.Field.FieldType as FieldType
import Form.Field.RadioCardOption as RadioCardOption
import Form.Field.Required as Required
import Form.Validate.Date as Date
import Form.Validate.Email as Email
import Form.Validate.Options as Options
import Form.Validate.Phone as Phone
import Form.Validate.Regex as RegexValidator
import Form.Validate.Required as Required
import Form.Validate.Types as Types
import Form.Validate.UrlValidator as UrlValidator
import Time


{-| Validator API for a StringField being valid.
-}
validate : Time.Posix -> Types.Validator
validate now locale field =
    -- The nullable option (e.g. "None of these apply") is always valid
    if Field.getStringValue_ field == Field.nullableOptionValue then
        Ok field

    else
        validateValue now locale field


validateValue : Time.Posix -> Types.Validator
validateValue now locale field =
    let
        requiredResult =
            Required.requiredValidator locale field
    in
    case requiredResult of
        Err err ->
            if Field.isRequired (Field.StringField_ field) == Required.Yes then
                Err err

            else
                Ok field

        Ok _ ->
            case field of
                Field.SimpleField { tipe, regexValidation } ->
                    let
                        simpleFieldValidator : Field.StringField -> Result Types.StringFieldError Field.StringField
                        simpleFieldValidator valField =
                            case tipe of
                                FieldType.Email ->
                                    Email.emailValidator locale valField

                                FieldType.Phone ->
                                    Phone.phoneValidator locale valField

                                FieldType.Url ->
                                    UrlValidator.urlValidator locale valField

                                FieldType.Text ->
                                    Ok valField

                                FieldType.TextArea ->
                                    Ok valField

                                FieldType.Time ->
                                    Ok valField
                    in
                    simpleFieldValidator field
                        |> Result.andThen (RegexValidator.regexValidator regexValidation)

                Field.DateField _ ->
                    Date.dateValidator now locale field

                Field.SelectField { options } ->
                    Options.optionsValidator options locale field

                Field.SearchableSelectField { options } ->
                    Options.optionsValidator options locale field

                Field.HttpSelectField { options } ->
                    Options.remoteOptionsValidator options locale field

                Field.HttpSearchableSelectField { options } ->
                    Options.remoteOptionsValidator options locale field

                Field.RadioField { options } ->
                    Options.optionsValidator options locale field

                Field.RadioCardField { options } ->
                    Options.optionsValidator (List.map RadioCardOption.toOption options) locale field

                Field.ColorField _ ->
                    Ok field


{-| Localised error message API for a StringField error.
-}
errorToMessage : Types.ErrorToMessage
errorToMessage locale field error =
    case error of
        Types.RequiredError ->
            Maybe.withDefault "Field is required" (Field.getRequiredMessage (Field.StringField_ field))

        Types.InvalidOption ->
            "Invalid option"

        Types.InvalidMobilePhoneNumber ->
            invalidMessage field (Phone.mobileErrorToMessage locale field)

        Types.InvalidPhoneNumber ->
            invalidMessage field "Invalid phone number"

        Types.InvalidEmail ->
            invalidMessage field "Invalid email address"

        Types.InvalidDate ->
            -- Only old browsers without a date picker should trigger this error
            invalidMessage field "Date format should be YYYY-MM-DD"

        Types.DateOutOfRange ->
            invalidMessage field "Date is outside the allowed range"

        Types.InvalidUrl ->
            invalidMessage field "Invalid url"

        Types.RegexIncongruence msg ->
            msg


invalidMessage : Field.StringField -> String -> String
invalidMessage field default =
    Maybe.withDefault default (Field.getInvalidMessage field)
