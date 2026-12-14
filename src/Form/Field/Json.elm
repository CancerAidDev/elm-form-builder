module Form.Field.Json exposing (decoder)

{-| Decode Field from Json


# Json

@docs decoder

-}

import Form.Field as Field
import Form.Field.ConditionalOptions as ConditionalOptions
import Form.Field.DecoderForOptions as DecoderForOptions
import Form.Field.Direction as Direction
import Form.Field.FieldType as FieldType
import Form.Field.GroupCheckboxType as GroupCheckboxType
import Form.Field.LabelExtraContent as LabelExtraContent
import Form.Field.Option as Option
import Form.Field.RadioCardOption as RadioCardOption
import Form.Field.RadioEnum as RadioEnum
import Form.Field.Required as Required
import Form.Field.Width as Width
import Form.Format.Email as EmailFormat
import Form.Lib.RegexValidation as RegexValidation
import Json.Decode as Decode
import Json.Decode.Pipeline as DecodePipeline
import Maybe.Extra as MaybeExtra
import RemoteData
import Set
import Time


type JsonField
    = JsonSimpleField JsonSimpleFieldProperties
    | JsonEmailField JsonEmailFieldProperties
    | JsonDateField JsonDateFieldProperties
    | JsonSelectField JsonSelectFieldProperties
    | JsonSearchableSelectField JsonSearchableSelectFieldProperties
    | JsonHttpSelectField JsonHttpSelectFieldProperties
    | JsonHttpSearchableSelectField JsonHttpSearchableSelectFieldProperties
    | JsonMultiSelectField JsonMultiSelectFieldProperties
    | JsonSearchableMultiSelectField JsonSearchableMultiSelectFieldProperties
    | JsonMultiHttpSelectField JsonMultiHttpSelectFieldProperties
    | JsonRadioField JsonRadioFieldProperties
    | JsonRadioCardField JsonRadioCardFieldProperties
    | JsonCheckboxField JsonCheckboxFieldProperties
    | JsonCheckboxGroupField JsonCheckboxGroupFieldProperties
    | JsonRadioBoolField JsonRadioBoolFieldProperties
    | JsonRadioEnumField JsonRadioEnumFieldProperties
    | JsonIntegerField JsonIntegerFieldProperties
    | JsonLinearScaleField JsonLinearScaleFieldProperties
    | JsonTagField JsonTagFieldProperties
    | JsonColorField JsonColorFieldProperties


type alias JsonTagFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , placeholder : Maybe String
    , value : String
    , tags : List String
    }


type alias JsonSimpleFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , tipe : FieldType.SimpleFieldType
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , invalidMessage : Maybe String
    , regexValidation : List RegexValidation.RegexValidation
    , nullableOptionLabel : Maybe String
    , placeholder : String
    }


type alias JsonEmailFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , tipe : FieldType.SimpleFieldType
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , invalidMessage : Maybe String
    , forbiddenDomains : List EmailFormat.ForbiddenDomain
    , value : String
    , nullableOptionLabel : Maybe String
    , placeholder : String
    }


type alias JsonDateFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , tipe : FieldType.DateFieldType
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , invalidMessage : Maybe String
    , minAge : Maybe Int
    , maxAge : Maybe Int
    }


type alias JsonColorFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , value : String
    , showHexValue : Bool
    }


type alias JsonSelectFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , default : Maybe String
    , options : List Option.Option
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , placeholder : String
    , hasSelectablePlaceholder : Bool
    , nullableOptionLabel : Maybe String
    }


type alias JsonSearchableSelectFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , default : Maybe String
    , options : List Option.Option
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , placeholder : String
    , hasSelectablePlaceholder : Bool
    , showDropdown : Bool
    , searchInput : String
    , nullableOptionLabel : Maybe String
    }


type alias JsonHttpSelectFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , default : Maybe String
    , url : String
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , placeholder : String
    , hasSelectablePlaceholder : Bool
    , decoderForOptions : DecoderForOptions.DecoderForOptions
    , nullableOptionLabel : Maybe String
    }


type alias JsonHttpSearchableSelectFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , default : Maybe String
    , url : String
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , placeholder : String
    , hasSelectablePlaceholder : Bool
    , showDropdown : Bool
    , searchInput : String
    , decoderForOptions : DecoderForOptions.DecoderForOptions
    , nullableOptionLabel : Maybe String
    }


type alias JsonMultiSelectFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , placeholder : String
    , options : List Option.Option
    , showDropdown : Bool
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    }


type alias JsonSearchableMultiSelectFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , placeholder : String
    , options : List Option.Option
    , showDropdown : Bool
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , searchInput : String
    , searchableOptions : List Option.Option
    }


type alias JsonMultiHttpSelectFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , placeholder : String
    , url : String
    , showDropdown : Bool
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , decoderForOptions : DecoderForOptions.DecoderForOptions
    }


type alias JsonCheckboxFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , tipe : FieldType.CheckboxFieldType
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    }


type alias JsonCheckboxGroupFieldProperties =
    { key : String
    , width : Width.Width
    , enabledBy : Maybe String
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , checkboxes : List Field.GroupCheckbox
    , requiredMessage : Maybe String
    }


type alias JsonRadioCardFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , default : Maybe String
    , options : List RadioCardOption.RadioCardOption
    , conditionalOptions : List (ConditionalOptions.ConditionalOptions RadioCardOption.RadioCardOption)
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    }


type alias JsonRadioFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , default : Maybe String
    , options : List Option.Option
    , direction : Direction.Direction
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    }


type alias JsonRadioBoolFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    }


type alias JsonRadioEnumFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , default : Maybe RadioEnum.Value
    , options : List RadioEnum.Value
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    }


type alias JsonIntegerFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , min : Maybe Int
    , max : Maybe Int
    }


type alias JsonLinearScaleFieldProperties =
    { required : Required.IsRequired
    , key : String
    , label : String
    , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
    , width : Width.Width
    , enabledBy : Maybe String
    , disabled : Maybe Bool
    , hidden : Maybe Bool
    , unhiddenBy : Maybe String
    , helperText : Maybe String
    , requiredMessage : Maybe String
    , min : Int
    , max : Int
    , leftLabel : Maybe String
    , rightLabel : Maybe String
    }


{-| -}
decoder : Time.Posix -> Int -> Decode.Decoder ( String, Field.Field )
decoder time order =
    Decode.field "type" FieldType.decoder
        |> Decode.andThen decoderForType
        |> Decode.map (toField time order)


decoderForType : FieldType.FieldType -> Decode.Decoder JsonField
decoderForType fieldType =
    case fieldType of
        FieldType.StringType (FieldType.SimpleType simpleType) ->
            case simpleType of
                FieldType.Email ->
                    Decode.map JsonEmailField decoderEmailJson

                _ ->
                    Decode.map JsonSimpleField (decoderSimpleJson simpleType)

        FieldType.StringType (FieldType.DateType dateType) ->
            Decode.map JsonDateField (decoderDateJson dateType)

        FieldType.StringType FieldType.Select ->
            Decode.map JsonSelectField decoderSelectJson

        FieldType.StringType FieldType.SearchableSelect ->
            Decode.map JsonSearchableSelectField decoderSearchableSelectJson

        FieldType.StringType FieldType.HttpSelect ->
            Decode.map JsonHttpSelectField decoderHttpSelectJson

        FieldType.StringType FieldType.HttpSearchableSelect ->
            Decode.map JsonHttpSearchableSelectField decoderHttpSearchableSelectJson

        FieldType.MultiStringType FieldType.MultiSelect ->
            Decode.map JsonMultiSelectField decoderMultiSelectJson

        FieldType.MultiStringType FieldType.SearchableMultiSelect ->
            Decode.map JsonSearchableMultiSelectField decoderSearchableMultiSelectJson

        FieldType.MultiStringType FieldType.MultiHttpSelect ->
            Decode.map JsonMultiHttpSelectField decoderMultiHttpSelectJson

        FieldType.MultiStringType FieldType.Tags ->
            Decode.map JsonTagField decoderTagJson

        FieldType.StringType FieldType.Radio ->
            Decode.map JsonRadioField decoderRadioJson

        FieldType.StringType FieldType.RadioCard ->
            Decode.map JsonRadioCardField decoderRadioCardJson

        FieldType.StringType FieldType.Color ->
            Decode.map JsonColorField decoderColorJson

        FieldType.BoolType (FieldType.CheckboxType checkboxFieldType) ->
            Decode.map JsonCheckboxField (decoderCheckboxJson checkboxFieldType)

        FieldType.GroupType FieldType.CheckboxGroup ->
            Decode.map JsonCheckboxGroupField decoderCheckboxGroupJson

        FieldType.BoolType FieldType.RadioBool ->
            Decode.map JsonRadioBoolField decoderRadioBoolJson

        FieldType.BoolType FieldType.RadioEnum ->
            Decode.map JsonRadioEnumField decoderRadioEnumJson

        FieldType.IntegerType FieldType.SimpleInteger ->
            Decode.map JsonIntegerField decoderIntegerJson

        FieldType.IntegerType FieldType.Age ->
            Decode.map JsonIntegerField decoderAgeJson

        FieldType.IntegerType FieldType.LinearScale ->
            Decode.map JsonLinearScaleField decoderLinearScaleJson


toField : Time.Posix -> Int -> JsonField -> ( String, Field.Field )
toField time order field =
    case field of
        JsonSimpleField { tipe, required, key, label, labelExtraContent, width, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage, invalidMessage, regexValidation, nullableOptionLabel, placeholder } ->
            ( key
            , Field.StringField_ <|
                Field.SimpleField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , tipe = tipe
                    , enabledBy = enabledBy
                    , order = order
                    , value = ""
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , invalidMessage = invalidMessage
                    , regexValidation = regexValidation
                    , nullableOptionLabel = nullableOptionLabel
                    , placeholder = placeholder
                    }
            )

        JsonEmailField { tipe, required, key, label, labelExtraContent, width, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage, invalidMessage, forbiddenDomains, value, nullableOptionLabel, placeholder } ->
            ( key
            , Field.StringField_ <|
                Field.SimpleField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , tipe = tipe
                    , enabledBy = enabledBy
                    , order = order
                    , value = value
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , invalidMessage = invalidMessage
                    , regexValidation =
                        RegexValidation.fromSuffixConstraints <|
                            List.map
                                (\forbiddenDomain -> ( forbiddenDomain.domain, forbiddenDomain.message ))
                                forbiddenDomains
                    , nullableOptionLabel = nullableOptionLabel
                    , placeholder = placeholder
                    }
            )

        JsonDateField { tipe, required, key, label, labelExtraContent, width, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage, invalidMessage, minAge, maxAge } ->
            let
                dateType : FieldType.DateFieldType
                dateType =
                    { tipe
                        | min = MaybeExtra.or (Maybe.map FieldType.DateMaxAge maxAge) tipe.min
                        , max = MaybeExtra.or (Maybe.map FieldType.DateMinAge minAge) tipe.max
                    }
            in
            ( key
            , Field.StringField_ <|
                Field.DateField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , tipe = dateType
                    , enabledBy = enabledBy
                    , order = order
                    , value = dateType.default |> Maybe.map (FieldType.dateConfigToString time) |> Maybe.withDefault ""
                    , parsedDate = Nothing
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , invalidMessage = invalidMessage
                    }
            )

        JsonColorField { required, key, label, labelExtraContent, width, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage, value, showHexValue } ->
            ( key
            , Field.StringField_ <|
                Field.ColorField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , value = value
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , showHexValue = showHexValue
                    }
            )

        JsonCheckboxField { tipe, required, key, label, labelExtraContent, width, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            ( key
            , Field.BoolField_ <|
                Field.CheckboxField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , tipe = tipe
                    , enabledBy = enabledBy
                    , order = order
                    , value = False
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    }
            )

        JsonCheckboxGroupField { key, width, enabledBy, disabled, hidden, unhiddenBy, helperText, checkboxes, requiredMessage } ->
            ( key
            , Field.GroupField_ <|
                Field.CheckboxGroupField
                    { width = width
                    , enabledBy = enabledBy
                    , order = order
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , checkboxes = checkboxes
                    , requiredMessage = requiredMessage
                    }
            )

        JsonSelectField { required, key, label, labelExtraContent, width, default, enabledBy, options, disabled, hidden, unhiddenBy, helperText, requiredMessage, placeholder, hasSelectablePlaceholder, nullableOptionLabel } ->
            ( key
            , Field.StringField_ <|
                Field.SelectField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , default = default
                    , options = options
                    , value = Maybe.withDefault "" default
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , placeholder = placeholder
                    , hasSelectablePlaceholder = hasSelectablePlaceholder
                    , nullableOptionLabel = nullableOptionLabel
                    }
            )

        JsonSearchableSelectField { required, key, label, labelExtraContent, width, default, enabledBy, options, disabled, hidden, unhiddenBy, helperText, requiredMessage, placeholder, hasSelectablePlaceholder, showDropdown, searchInput, nullableOptionLabel } ->
            ( key
            , Field.StringField_ <|
                Field.SearchableSelectField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , default = default
                    , options = options
                    , value = Maybe.withDefault "" default
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , placeholder = placeholder
                    , hasSelectablePlaceholder = hasSelectablePlaceholder
                    , showDropdown = showDropdown
                    , searchInput = searchInput
                    , nullableOptionLabel = nullableOptionLabel
                    }
            )

        JsonHttpSelectField { required, key, label, labelExtraContent, width, default, enabledBy, url, disabled, hidden, unhiddenBy, helperText, requiredMessage, placeholder, hasSelectablePlaceholder, decoderForOptions, nullableOptionLabel } ->
            ( key
            , Field.StringField_ <|
                Field.HttpSelectField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , url = url
                    , default = default
                    , options = RemoteData.NotAsked
                    , value = Maybe.withDefault "" default
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , placeholder = placeholder
                    , hasSelectablePlaceholder = hasSelectablePlaceholder
                    , decoderForOptions = decoderForOptions
                    , nullableOptionLabel = nullableOptionLabel
                    }
            )

        JsonHttpSearchableSelectField { required, key, label, labelExtraContent, width, default, url, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage, placeholder, hasSelectablePlaceholder, showDropdown, searchInput, decoderForOptions, nullableOptionLabel } ->
            ( key
            , Field.StringField_ <|
                Field.HttpSearchableSelectField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , url = url
                    , default = default
                    , options = RemoteData.NotAsked
                    , value = Maybe.withDefault "" default
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , placeholder = placeholder
                    , hasSelectablePlaceholder = hasSelectablePlaceholder
                    , showDropdown = showDropdown
                    , searchInput = searchInput
                    , decoderForOptions = decoderForOptions
                    , nullableOptionLabel = nullableOptionLabel
                    }
            )

        JsonRadioCardField { required, key, label, labelExtraContent, width, default, enabledBy, options, conditionalOptions, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            ( key
            , Field.StringField_ <|
                Field.RadioCardField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , default = default
                    , options = options
                    , conditionalOptions = conditionalOptions
                    , value = Maybe.withDefault "" default
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    }
            )

        JsonRadioField { required, key, label, labelExtraContent, width, default, enabledBy, options, direction, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            ( key
            , Field.StringField_ <|
                Field.RadioField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , default = default
                    , options = options
                    , value = Maybe.withDefault "" default
                    , direction = direction
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    }
            )

        JsonIntegerField { required, key, label, labelExtraContent, width, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage, min, max } ->
            ( key
            , Field.IntegerField_ <|
                Field.SimpleIntegerField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , value = Nothing
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , min = min
                    , max = max
                    }
            )

        JsonLinearScaleField { required, key, label, labelExtraContent, width, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage, min, max, leftLabel, rightLabel } ->
            ( key
            , Field.IntegerField_ <|
                Field.LinearScaleField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , value = Nothing
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , min = min
                    , max = max
                    , leftLabel = leftLabel
                    , rightLabel = rightLabel
                    }
            )

        JsonRadioEnumField { required, key, label, labelExtraContent, width, default, enabledBy, options, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            ( key
            , Field.BoolField_ <|
                Field.RadioEnumField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , default = default
                    , options = options
                    , value = default
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    }
            )

        JsonRadioBoolField { required, key, label, labelExtraContent, width, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            ( key
            , Field.BoolField_ <|
                Field.RadioBoolField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , value = Nothing
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    }
            )

        JsonMultiSelectField { required, key, label, labelExtraContent, width, placeholder, showDropdown, enabledBy, options, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            ( key
            , Field.MultiStringField_ <|
                Field.MultiSelectField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , placeholder = placeholder
                    , showDropdown = showDropdown
                    , options = options
                    , value = Set.empty
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    }
            )

        JsonSearchableMultiSelectField { required, key, label, labelExtraContent, width, placeholder, showDropdown, enabledBy, options, disabled, hidden, unhiddenBy, helperText, requiredMessage, searchableOptions, searchInput } ->
            ( key
            , Field.MultiStringField_ <|
                Field.SearchableMultiSelectField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , placeholder = placeholder
                    , showDropdown = showDropdown
                    , options = options
                    , value = Set.empty
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , searchInput = searchInput
                    , searchableOptions = searchableOptions
                    }
            )

        JsonMultiHttpSelectField { required, key, label, labelExtraContent, width, placeholder, showDropdown, enabledBy, url, disabled, hidden, unhiddenBy, helperText, requiredMessage, decoderForOptions } ->
            ( key
            , Field.MultiStringField_ <|
                Field.MultiHttpSelectField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , url = url
                    , placeholder = placeholder
                    , showDropdown = showDropdown
                    , options = RemoteData.NotAsked
                    , value = Set.empty
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , decoderForOptions = decoderForOptions
                    }
            )

        JsonTagField { required, key, label, labelExtraContent, width, enabledBy, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            ( key
            , Field.MultiStringField_ <|
                Field.TagField
                    { required = required
                    , label = label
                    , labelExtraContent = labelExtraContent
                    , width = width
                    , enabledBy = enabledBy
                    , order = order
                    , value = Set.empty
                    , inputBar = ""
                    , disabled = Maybe.withDefault False disabled
                    , hidden = Maybe.withDefault False hidden
                    , unhiddenBy = unhiddenBy
                    , helperText = helperText
                    , requiredMessage = requiredMessage
                    , placeholder = Nothing
                    }
            )


decoderSimpleJson : FieldType.SimpleFieldType -> Decode.Decoder JsonSimpleFieldProperties
decoderSimpleJson tipe =
    Decode.succeed JsonSimpleFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.hardcoded tipe
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "invalidMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "regex_validation" (Decode.list RegexValidation.decoder) []
        |> DecodePipeline.optional "nullableOptionLabel" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "placeholder" Decode.string ""


decoderEmailJson : Decode.Decoder JsonEmailFieldProperties
decoderEmailJson =
    Decode.succeed JsonEmailFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.hardcoded FieldType.Email
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "invalidMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "forbidden_domains" (Decode.list EmailFormat.decoderForbiddenDomain) []
        |> DecodePipeline.optional "value" Decode.string ""
        |> DecodePipeline.optional "nullableOptionLabel" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "placeholder" Decode.string ""


decoderDateJson : FieldType.DateFieldType -> Decode.Decoder JsonDateFieldProperties
decoderDateJson tipe =
    Decode.succeed JsonDateFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.hardcoded tipe
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "invalidMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "minAge" (Decode.map Just Decode.int) Nothing
        |> DecodePipeline.optional "maxAge" (Decode.map Just Decode.int) Nothing


decoderColorJson : Decode.Decoder JsonColorFieldProperties
decoderColorJson =
    Decode.succeed JsonColorFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "value" Decode.string "#000000"
        |> DecodePipeline.optional "show_hex" Decode.bool False


decoderCheckboxJson : FieldType.CheckboxFieldType -> Decode.Decoder JsonCheckboxFieldProperties
decoderCheckboxJson tipe =
    Decode.succeed JsonCheckboxFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.hardcoded tipe
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing


decoderCheckboxGroupJson : Decode.Decoder JsonCheckboxGroupFieldProperties
decoderCheckboxGroupJson =
    Decode.succeed JsonCheckboxGroupFieldProperties
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.required "checkboxes" (Decode.list decoderGroupCheckbox)
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing


decoderGroupCheckbox : Decode.Decoder Field.GroupCheckbox
decoderGroupCheckbox =
    Decode.succeed (\key label required tipe -> { key = key, label = label, required = required, tipe = tipe, value = False })
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.optional "type" (Decode.map Just GroupCheckboxType.decoder) Nothing


decoderSelectJson : Decode.Decoder JsonSelectFieldProperties
decoderSelectJson =
    Decode.succeed JsonSelectFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "default" (Decode.maybe Decode.string) Nothing
        |> DecodePipeline.required "options" (Decode.list Option.decoder)
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "placeholder" Decode.string ""
        |> DecodePipeline.optional "hasSelectablePlaceholder" Decode.bool True
        |> DecodePipeline.optional "nullableOptionLabel" (Decode.map Just Decode.string) Nothing


decoderSearchableSelectJson : Decode.Decoder JsonSearchableSelectFieldProperties
decoderSearchableSelectJson =
    Decode.succeed JsonSearchableSelectFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "default" (Decode.maybe Decode.string) Nothing
        |> DecodePipeline.required "options" (Decode.list Option.decoder)
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "placeholder" Decode.string ""
        |> DecodePipeline.optional "hasSelectablePlaceholder" Decode.bool True
        |> DecodePipeline.hardcoded False
        |> DecodePipeline.hardcoded ""
        |> DecodePipeline.optional "nullableOptionLabel" (Decode.map Just Decode.string) Nothing


decoderHttpSelectJson : Decode.Decoder JsonHttpSelectFieldProperties
decoderHttpSelectJson =
    Decode.succeed JsonHttpSelectFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "default" (Decode.maybe Decode.string) Nothing
        |> DecodePipeline.required "url" Decode.string
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "placeholder" Decode.string ""
        |> DecodePipeline.optional "hasSelectablePlaceholder" Decode.bool True
        |> DecodePipeline.required "decoderForOptions" DecoderForOptions.decoder
        |> DecodePipeline.optional "nullableOptionLabel" (Decode.map Just Decode.string) Nothing


decoderHttpSearchableSelectJson : Decode.Decoder JsonHttpSearchableSelectFieldProperties
decoderHttpSearchableSelectJson =
    Decode.succeed JsonHttpSearchableSelectFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "default" (Decode.maybe Decode.string) Nothing
        |> DecodePipeline.required "url" Decode.string
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "placeholder" Decode.string ""
        |> DecodePipeline.optional "hasSelectablePlaceholder" Decode.bool True
        |> DecodePipeline.hardcoded False
        |> DecodePipeline.hardcoded ""
        |> DecodePipeline.required "decoderForOptions" DecoderForOptions.decoder
        |> DecodePipeline.optional "nullableOptionLabel" (Decode.map Just Decode.string) Nothing


decoderMultiSelectJson : Decode.Decoder JsonMultiSelectFieldProperties
decoderMultiSelectJson =
    Decode.succeed JsonMultiSelectFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.required "placeholder" Decode.string
        |> DecodePipeline.required "options" (Decode.list Option.decoder)
        |> DecodePipeline.hardcoded False
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing


decoderSearchableMultiSelectJson : Decode.Decoder JsonSearchableMultiSelectFieldProperties
decoderSearchableMultiSelectJson =
    Decode.succeed JsonSearchableMultiSelectFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.required "placeholder" Decode.string
        |> DecodePipeline.required "options" (Decode.list Option.decoder)
        |> DecodePipeline.hardcoded False
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.hardcoded ""
        |> DecodePipeline.required "searchableOptions" (Decode.list Option.decoder)


decoderMultiHttpSelectJson : Decode.Decoder JsonMultiHttpSelectFieldProperties
decoderMultiHttpSelectJson =
    Decode.succeed JsonMultiHttpSelectFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.required "placeholder" Decode.string
        |> DecodePipeline.required "url" Decode.string
        |> DecodePipeline.hardcoded False
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.required "decoderForOptions" DecoderForOptions.decoder


decoderRadioCardJson : Decode.Decoder JsonRadioCardFieldProperties
decoderRadioCardJson =
    Decode.succeed JsonRadioCardFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "default" (Decode.maybe Decode.string) Nothing
        |> DecodePipeline.required "options" (Decode.list RadioCardOption.decoder)
        |> DecodePipeline.optional "conditionalOptions" (Decode.list (ConditionalOptions.decoder RadioCardOption.decoder)) []
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing


decoderRadioJson : Decode.Decoder JsonRadioFieldProperties
decoderRadioJson =
    Decode.succeed JsonRadioFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "default" (Decode.maybe Decode.string) Nothing
        |> DecodePipeline.required "options" (Decode.list Option.decoder)
        |> DecodePipeline.optional "direction" Direction.decoder Direction.Column
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing


decoderRadioBoolJson : Decode.Decoder JsonRadioBoolFieldProperties
decoderRadioBoolJson =
    Decode.succeed JsonRadioBoolFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing


decoderRadioEnumJson : Decode.Decoder JsonRadioEnumFieldProperties
decoderRadioEnumJson =
    Decode.succeed JsonRadioEnumFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "default" (Decode.maybe RadioEnum.decoder) Nothing
        |> DecodePipeline.required "options" (Decode.list RadioEnum.decoder)
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing


decoderIntegerJson : Decode.Decoder JsonIntegerFieldProperties
decoderIntegerJson =
    Decode.succeed JsonIntegerFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "min" (Decode.map Just Decode.int) Nothing
        |> DecodePipeline.optional "max" (Decode.map Just Decode.int) Nothing


decoderAgeJson : Decode.Decoder JsonIntegerFieldProperties
decoderAgeJson =
    Decode.succeed JsonIntegerFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "min" (Decode.map Just Decode.int) FieldType.minAgeDefault
        |> DecodePipeline.optional "max" (Decode.map Just Decode.int) FieldType.maxAgeDefault


decoderLinearScaleJson : Decode.Decoder JsonLinearScaleFieldProperties
decoderLinearScaleJson =
    Decode.succeed JsonLinearScaleFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.required "min" Decode.int
        |> DecodePipeline.required "max" Decode.int
        |> DecodePipeline.optional "leftLabel" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "rightLabel" (Decode.map Just Decode.string) Nothing


decoderTagJson : Decode.Decoder JsonTagFieldProperties
decoderTagJson =
    Decode.succeed JsonTagFieldProperties
        |> DecodePipeline.required "required" Required.decoder
        |> DecodePipeline.required "key" Decode.string
        |> DecodePipeline.required "label" Decode.string
        |> DecodePipeline.optional "labelExtraContent" (Decode.map Just LabelExtraContent.decoder) Nothing
        |> DecodePipeline.required "width" Width.decoder
        |> DecodePipeline.optional "enabledBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "disabled" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "hidden" (Decode.map Just Decode.bool) Nothing
        |> DecodePipeline.optional "unhiddenBy" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "helperText" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "requiredMessage" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.optional "placeholder" (Decode.map Just Decode.string) Nothing
        |> DecodePipeline.required "inputBar" Decode.string
        |> DecodePipeline.required "value" (Decode.list Decode.string)
