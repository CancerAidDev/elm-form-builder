module Form.Validate exposing
    ( validate, validateField, validateIntegerField, Error, IntegerError(..)
    , isValid
    , errorToMessage, fieldErrorToMessage
    )

{-| Form.Validate


# Validate

@docs validate, validateField, validateIntegerField, Error, IntegerError


# Predicates

@docs isValid


# Errors

@docs errorToMessage, fieldErrorToMessage

-}

import Dict
import Form.Field as Field
import Form.Field.FieldType as FieldType
import Form.Field.RadioEnum as RadioEnum
import Form.Field.Required as Required
import Form.Fields as Fields
import Form.Format.ForSubmission as ForSubmission
import Form.Locale as Locale
import Form.Validate.StringField as ValidateStringField
import Form.Validate.Types as StringFieldTypes
import Maybe.Extra as MaybeExtra
import Set
import Time


{-| -}
validateField : Time.Posix -> Locale.Locale -> Fields.Fields -> Field.Field -> Result Error Field.Field
validateField now locale fields field =
    case field of
        Field.StringField_ stringField ->
            ValidateStringField.validate now locale (Fields.resolveStringFieldOptions fields stringField)
                |> Result.map
                    (\validField ->
                        Field.StringField_ (Field.updateStringValue_ (ForSubmission.formatForSubmission locale validField) stringField)
                    )
                |> Result.mapError (StringError_ stringField)

        Field.MultiStringField_ multiStringField ->
            validateMultiStringField multiStringField
                |> Result.map
                    (\updatedValue ->
                        Field.MultiStringField_ (Field.updateMultiStringValue_ updatedValue multiStringField)
                    )
                |> Result.mapError MultiStringError_

        Field.BoolField_ (Field.CheckboxField properties) ->
            validateBoolField properties
                |> Result.map
                    (\updatedValue ->
                        Field.BoolField_
                            (Field.updateCheckboxValue_
                                updatedValue
                                (Field.CheckboxField properties)
                            )
                    )
                |> Result.mapError BoolError_

        Field.BoolField_ (Field.RadioBoolField properties) ->
            validateRadioBoolField fields field properties
                |> Result.map
                    (\updatedValue ->
                        Field.BoolField_
                            (Field.updateRadioBoolValue_
                                updatedValue
                                (Field.RadioBoolField properties)
                            )
                    )
                |> Result.mapError BoolError_

        Field.BoolField_ (Field.RadioEnumField properties) ->
            validateRadioEnumField properties
                |> Result.map
                    (\updatedValue ->
                        Field.BoolField_
                            (Field.updateRadioEnumValue_
                                updatedValue
                                (Field.RadioEnumField properties)
                            )
                    )
                |> Result.mapError BoolError_

        Field.GroupField_ (Field.CheckboxGroupField properties) ->
            validateCheckboxGroup properties
                |> Result.map (always field)
                |> Result.mapError CheckboxGroupError_

        Field.IntegerField_ integerField ->
            validateIntegerField integerField
                |> Result.map
                    (\updatedValue ->
                        Field.IntegerField_ (Field.updateIntegerValue_ updatedValue integerField)
                    )
                |> Result.mapError IntegerError_


validateMultiStringField : Field.MultiStringField -> Result MultiStringError (Set.Set String)
validateMultiStringField field =
    if Set.isEmpty (Field.getMultiStringValue_ field) && Field.isRequired (Field.MultiStringField_ field) == Required.Yes then
        Err NoneSelectedError

    else
        Ok (Field.getMultiStringValue_ field)


validateBoolField : Field.CheckboxFieldProperties -> Result BoolError Bool
validateBoolField properties =
    if properties.tipe == FieldType.Checkbox then
        Ok properties.value

    else if properties.value == True then
        Ok True

    else
        Err ConsentIsRequired


validateCheckboxGroup : Field.CheckboxGroupFieldProperties -> Result CheckboxGroupError ()
validateCheckboxGroup properties =
    if List.any (\checkbox -> checkbox.required == Required.Yes && not checkbox.value) properties.checkboxes then
        Err (CheckboxRequired properties.requiredMessage)

    else
        Ok ()


validateRadioBoolField : Fields.Fields -> Field.Field -> Field.RadioBoolFieldProperties -> Result BoolError (Maybe Bool)
validateRadioBoolField fields field properties =
    if Fields.isEnabled fields field && properties.required == Required.Yes then
        case properties.value of
            Nothing ->
                Err EmptyBoolError

            _ ->
                Ok properties.value

    else
        Ok properties.value


validateRadioEnumField : Field.RadioEnumFieldProperties -> Result BoolError (Maybe RadioEnum.Value)
validateRadioEnumField properties =
    if properties.required == Required.Yes then
        case properties.value of
            Nothing ->
                Err EmptyBoolError

            _ ->
                Ok properties.value

    else
        Ok properties.value


{-| Validator API for an IntegerField being valid.
-}
validateIntegerField : Field.IntegerField -> Result IntegerError (Maybe Int)
validateIntegerField field =
    case Field.getIntegerValue (Field.IntegerField_ field) of
        Just value ->
            let
                valueRange : ( Maybe Int, Maybe Int )
                valueRange =
                    case field of
                        Field.SimpleIntegerField properties ->
                            ( properties.min, properties.max )

                        Field.LinearScaleField properties ->
                            ( Just properties.min, Just properties.max )
            in
            case valueRange of
                ( Just min, Just max ) ->
                    if min <= value && value <= max then
                        Ok (Just value)

                    else
                        Err (GreaterThanMaxOrLessThanMin min max)

                ( Just min, Nothing ) ->
                    if min <= value then
                        Ok (Just value)

                    else
                        Err (LessThanMin min)

                ( Nothing, Just max ) ->
                    if value <= max then
                        Ok (Just value)

                    else
                        Err (GreaterThanMax max)

                ( Nothing, Nothing ) ->
                    Ok (Just value)

        _ ->
            if Field.isRequired (Field.IntegerField_ field) == Required.Yes then
                Err EmptyIntegerError

            else
                Ok Nothing


{-| -}
validate : Time.Posix -> Locale.Locale -> Fields.Fields -> Maybe Fields.Fields
validate now locale fields =
    fields
        |> Dict.foldl
            (\key field acc ->
                Result.toMaybe (validateField now locale fields field)
                    |> Maybe.andThen (\value -> Maybe.map (Dict.insert key value) acc)
            )
            (Just Dict.empty)


{-| -}
isValid : Time.Posix -> Locale.Locale -> Fields.Fields -> Bool
isValid now locale =
    validate now locale >> MaybeExtra.isJust


type MultiStringError
    = NoneSelectedError


type BoolError
    = ConsentIsRequired
    | EmptyBoolError


type CheckboxGroupError
    = CheckboxRequired (Maybe String)


{-| -}
type IntegerError
    = GreaterThanMax Int
    | LessThanMin Int
    | GreaterThanMaxOrLessThanMin Int Int
    | EmptyIntegerError


{-| -}
type Error
    = StringError_ Field.StringField StringFieldTypes.StringFieldError
    | MultiStringError_ MultiStringError
    | BoolError_ BoolError
    | CheckboxGroupError_ CheckboxGroupError
    | IntegerError_ IntegerError


{-| Like `errorToMessage`, but also applies the field's custom `requiredMessage` to required-type
errors (no selection, consent, empty radio or integer) of every field type. String fields already
apply their custom messages in `errorToMessage`.
-}
fieldErrorToMessage : Locale.Locale -> Field.Field -> Error -> String
fieldErrorToMessage locale field error =
    let
        required : String -> String
        required default =
            Maybe.withDefault default (Field.getRequiredMessage field)
    in
    case error of
        MultiStringError_ NoneSelectedError ->
            required "At least one selection is required"

        BoolError_ ConsentIsRequired ->
            required "Consent is required"

        BoolError_ EmptyBoolError ->
            required "Field is required"

        IntegerError_ EmptyIntegerError ->
            required "Field is required"

        _ ->
            errorToMessage locale error


{-| -}
errorToMessage : Locale.Locale -> Error -> String
errorToMessage locale error =
    case error of
        StringError_ field err ->
            ValidateStringField.errorToMessage locale field err

        MultiStringError_ NoneSelectedError ->
            "At least one selection is required"

        BoolError_ ConsentIsRequired ->
            "Consent is required"

        BoolError_ EmptyBoolError ->
            "Field is required"

        CheckboxGroupError_ (CheckboxRequired customMessage) ->
            Maybe.withDefault "Field is required" customMessage

        IntegerError_ (GreaterThanMax max) ->
            "Must be less than " ++ String.fromInt max

        IntegerError_ (LessThanMin min) ->
            "Must be greater than " ++ String.fromInt min

        IntegerError_ (GreaterThanMaxOrLessThanMin min max) ->
            "Must be between " ++ String.fromInt min ++ " and " ++ String.fromInt max

        IntegerError_ EmptyIntegerError ->
            "Field is required"
