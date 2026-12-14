module Form.Field exposing
    ( Field(..), StringField(..), MultiStringField(..), BoolField(..), IntegerField(..), GroupField(..)
    , CommonFieldProperties, ColorFieldProperties, DateFieldProperties, SimpleFieldProperties, SelectFieldProperties, SearchableSelectFieldProperties, HttpSelectFieldProperties, HttpSearchableSelectFieldProperties, MultiSelectFieldProperties, SearchableMultiSelectFieldProperties, MultiHttpSelectFieldProperties, RadioFieldProperties, RadioCardFieldProperties, BoolFieldProperties, CheckboxFieldProperties, RadioBoolFieldProperties, RadioEnumFieldProperties, StringFieldProperties, TagFieldProperties, FieldProperties, IntegerFieldProperties, SimpleIntegerFieldProperties, LinearScaleFieldProperties, GroupFieldProperties, GroupCheckbox, CheckboxGroupFieldProperties
    , ageDefault, integerDefault, linearScaleDefault, checkboxDefault, checkboxGroupDefault, colorDefault, dateDefault, emailDefault, httpSelectDefault, searchableSelectDefault, httpSearchableSelectDefault, multiHttpSelectDefault, multiSelectDefault, phoneDefault, timeDefault, radioBoolDefault, radioDefault, radioCardDefault, radioEnumDefault, searchableMultiSelectDefault, selectDefault, tagDefault, textAreaDefault, textDefault, urlDefault
    , integer, linearScale, checkbox, checkboxGroup, color, date, httpSelect, text, multiHttpSelect, multiSelect, radio, radioCard, radioBool, radioEnum, searchableSelect, httpSearchableSelect, searchableMultiSelect, select, tag, url, phone, time, textArea, email
    , setDateDefault, setDateFuture, setDateOfBirth, setDatePast, setMinDate, setMaxDate, setMinAge, setMaxAge, setMinDateOffset, setMaxDateOffset, setMin, setMax, setMinScale, setMaxScale, setLeftLabel, setRightLabel, setDefault, setDirection, setDisabled, setEnabledBy, setForbiddenEmailDomains, setHelperText, setHidden, setInvalidMessage, setIsRequired, setLabel, setLabelExtraContent, setNullableOptionLabel, setOptions, setConditionalOptions, setOrder, setPlaceholder, setRegexValidation, setRemoteUrl, setRequiredMessage, setSearchableOptions, setSelectablePlaceholder, setShowHexValue, setTagsInputBar, setUnhiddenBy, setValue, setWidth
    , nullableOptionValue
    , getBoolProperties, getCheckboxGroupTypes, getEnabledBy, getUnhiddenBy, getHelperText, getRequiredMessage, getInvalidMessage, getLabel, getLabelExtraContent, getIntegerValue, getOrder, getProperties, getStringType, getStringValue, getStringValue_, getParsedDateValue_, getMultiStringValue_, getType, getUrl, getMax, getMin, getDecoderForOptions
    , resetValueToDefault, updateBoolValue, updateCheckboxValue_, updateCheckboxGroupValue, updateIntegerValue, updateIntegerValue_, updateRadioBoolValue, updateRadioBoolValue_, updateRadioEnumValue, updateRadioEnumValue_, updateRemoteOptions, updateStringValue, updateParsedDateValue, updateStringDisabled, updateMultiStringOption, updateStringValue_, updateMultiStringValue_, updateShowDropdown, maybeUpdateStringValue, updateTagsInputBarValue, updateTagsValue, updateTagsValue_, updateSearchableSelectInput
    , isCheckbox, isCheckboxGroup, isRequired, isSpanLabel
    , encode
    , dictFieldKey
    )

{-| Field type and helper functions


# Field

@docs Field, StringField, MultiStringField, BoolField, IntegerField, GroupField


# Properties

@docs CommonFieldProperties, ColorFieldProperties, DateFieldProperties, SimpleFieldProperties, SelectFieldProperties, SearchableSelectFieldProperties, HttpSelectFieldProperties, HttpSearchableSelectFieldProperties, MultiSelectFieldProperties, SearchableMultiSelectFieldProperties, MultiHttpSelectFieldProperties, RadioFieldProperties, RadioCardFieldProperties, BoolFieldProperties, CheckboxFieldProperties, RadioBoolFieldProperties, RadioEnumFieldProperties, StringFieldProperties, TagFieldProperties, FieldProperties, IntegerFieldProperties, SimpleIntegerFieldProperties, LinearScaleFieldProperties, GroupFieldProperties, GroupCheckbox, CheckboxGroupFieldProperties


# Default Properties

@docs ageDefault, integerDefault, linearScaleDefault, checkboxDefault, checkboxGroupDefault, colorDefault, dateDefault, emailDefault, httpSelectDefault, searchableSelectDefault, httpSearchableSelectDefault, multiHttpSelectDefault, multiSelectDefault, phoneDefault, timeDefault, radioBoolDefault, radioDefault, radioCardDefault, radioEnumDefault, searchableMultiSelectDefault, selectDefault, tagDefault, textAreaDefault, textDefault, urlDefault


# Constructors

@docs integer, linearScale, checkbox, checkboxGroup, color, date, httpSelect, text, multiHttpSelect, multiSelect, radio, radioCard, radioBool, radioEnum, searchableSelect, httpSearchableSelect, searchableMultiSelect, select, tag, url, phone, time, textArea, email


# Construction Property Setters

@docs setDateDefault, setDateFuture, setDateOfBirth, setDatePast, setMinDate, setMaxDate, setMinAge, setMaxAge, setMinDateOffset, setMaxDateOffset, setMin, setMax, setMinScale, setMaxScale, setLeftLabel, setRightLabel, setDefault, setDirection, setDisabled, setEnabledBy, setForbiddenEmailDomains, setHelperText, setHidden, setInvalidMessage, setIsRequired, setLabel, setLabelExtraContent, setNullableOptionLabel, setOptions, setConditionalOptions, setOrder, setPlaceholder, setRegexValidation, setRemoteUrl, setRequiredMessage, setSearchableOptions, setSelectablePlaceholder, setShowHexValue, setTagsInputBar, setUnhiddenBy, setValue, setWidth

@docs nullableOptionValue


# Getters

@docs getBoolProperties, getCheckboxGroupTypes, getEnabledBy, getUnhiddenBy, getHelperText, getRequiredMessage, getInvalidMessage, getLabel, getLabelExtraContent, getIntegerValue, getOrder, getProperties, getStringType, getStringValue, getStringValue_, getParsedDateValue_, getMultiStringValue_, getType, getUrl, getMax, getMin, getDecoderForOptions


# Setters

@docs resetValueToDefault, updateBoolValue, updateCheckboxValue_, updateCheckboxGroupValue, updateIntegerValue, updateIntegerValue_, updateRadioBoolValue, updateRadioBoolValue_, updateRadioEnumValue, updateRadioEnumValue_, updateRemoteOptions, updateStringValue, updateParsedDateValue, updateStringDisabled, updateMultiStringOption, updateStringValue_, updateMultiStringValue_, updateShowDropdown, maybeUpdateStringValue, updateTagsInputBarValue, updateTagsValue, updateTagsValue_, updateSearchableSelectInput


# Predicates

@docs isCheckbox, isCheckboxGroup, isRequired, isSpanLabel


# Encode

@docs encode


# Dictionary Fields

@docs dictFieldKey

-}

import Form.Field.ConditionalOptions as ConditionalOptions
import Form.Field.DecoderForOptions as DecoderForOptions exposing (DecoderForOptions)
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
import Http.Detailed as HttpDetailed
import Json.Encode as Encode
import Json.Encode.Extra as EncodeExtra
import RemoteData
import Set
import Time
import Time.Extra as TimeExtra



-- MAKERS


{-| Makes an input field, defaulting to text input.

In addition to the common builders, the following are available:

  - `setRegexValidation (List RegexValidation.RegexValidation)`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
text : SimpleFieldProperties -> Field
text =
    StringField_ << SimpleField


{-| Makes an email input field.

In addition to the common builders, the following are available:

  - `setForbiddenEmailDomains (List EmailFormat.ForbiddenDomain)`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
email : SimpleFieldProperties -> Field
email =
    StringField_ << SimpleField << setTipe FieldType.Email


{-| Makes a time field.

In addition to the common builders, the following are available:

  - `setRegexValidation (List RegexValidation.RegexValidation)`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
time : SimpleFieldProperties -> Field
time =
    StringField_ << SimpleField << setTipe FieldType.Time


{-| Makes a browser native colour picker field. The value is a `#rrggbb` hex string.

In addition to the common builders, the following are available:

  - `setShowHexValue` (renders the hex value next to the picker)

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
color : ColorFieldProperties -> Field
color =
    StringField_ << ColorField


{-| Makes a phone field.

In addition to the common builders, the following are available:

  - `setRegexValidation (List RegexValidation.RegexValidation)`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
phone : SimpleFieldProperties -> Field
phone =
    StringField_ << SimpleField << setTipe FieldType.Phone


{-| Makes a url field.

In addition to the common builders, the following are available:

  - `setRegexValidation (List RegexValidation.RegexValidation)`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
url : SimpleFieldProperties -> Field
url =
    StringField_ << SimpleField << setTipe FieldType.Url


{-| Makes a multiline text area field.

In addition to the common builders, the following are available:

  - `setRegexValidation (List RegexValidation.RegexValidation)`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
textArea : SimpleFieldProperties -> Field
textArea =
    StringField_ << SimpleField << setTipe FieldType.TextArea


{-| Makes a date input field. By default, dates 100 years from the start of the Unix epoch (00:00:00 UTC on 1 January 1970) are allowed. Use setters to customise this.

In addition to the common builders, the following are available:

  - `setDateOfBirth`
  - `setMinAge Int`
  - `setMaxAge Int`
  - `setDateFuture`
  - `setDatePast`
  - `setDateBounds Time.Posix Time.Posix`
  - `setDateOffset ( TimeExtra.Interval, Int ) ( TimeExtra.Interval, Int )`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
date : DateFieldProperties -> Field
date =
    StringField_ << DateField


{-| Makes an age input field.

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
integer : SimpleIntegerFieldProperties -> Field
integer =
    IntegerField_ << SimpleIntegerField


{-| Makes a linear scale input field.

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
linearScale : LinearScaleFieldProperties -> Field
linearScale =
    IntegerField_ << LinearScaleField


{-| Makes a tag field.

In addition to the common builders, the following are available:

  - `setTagsInputBar String`
  - `setPlaceholder (Maybe String)`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
tag : TagFieldProperties -> Field
tag =
    MultiStringField_ << TagField


{-| Makes a checkbox field.

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
checkbox : CheckboxFieldProperties -> Field
checkbox =
    BoolField_ << CheckboxField


{-| Makes a checkbox group field: several checkboxes sharing a single error message.

Group builders:

  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
checkboxGroup : CheckboxGroupFieldProperties -> Field
checkboxGroup =
    GroupField_ << CheckboxGroupField


{-| Makes a radio field.

In addition to the common builders, the following are available:

  - `setDefault String`
  - `setOptions (List Option.Option)`
  - `setDirection Direction.Direction`

A list of options needs to be passed in, but setters passed in will override these.

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
radio : List Option.Option -> RadioFieldProperties -> Field
radio options =
    StringField_ << RadioField << setOptions options


{-| Makes a radio field where each option is displayed as a card.

Each option is a `RadioCardOption`: a value and label, and optionally a label image, description, background image and selected background image.

In addition to the common builders, the following are available:

  - `setDefault String`
  - `setOptions (List RadioCardOption.RadioCardOption)`
  - `setConditionalOptions (List (ConditionalOptions.ConditionalOptions RadioCardOption.RadioCardOption))`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setOptions (List RadioCardOption.RadioCardOption)`
  - `setConditionalOptions (List (ConditionalOptions.ConditionalOptions RadioCardOption.RadioCardOption))`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
radioCard : List RadioCardOption.RadioCardOption -> RadioCardFieldProperties -> Field
radioCard options =
    StringField_ << RadioCardField << setOptions options


{-| Makes a boolean radio field.

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
radioBool : RadioBoolFieldProperties -> Field
radioBool =
    BoolField_ << RadioBoolField


{-| Makes a radio field for selection of Yes/No/N/A enums, with all three as an option by default. Override with setOptions.

In addition to the common builders, the following are available:

  - `setDefault RadioEnum.Value`
  - `setOptions (List RadioEnum.Value)`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
radioEnum : RadioEnumFieldProperties -> Field
radioEnum =
    BoolField_ << RadioEnumField


{-| Makes a drop-down select field from a list of options.

In addition to the common builders, the following are available:

  - `setDefault String`
  - `setOptions (List Option.Option)`
  - `setPlaceholder String`
  - `setSelectablePlaceholder`

A list of options needs to be passed in, but setters passed in will override these.

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
select : List Option.Option -> SelectFieldProperties {} -> Field
select options =
    StringField_ << SelectField << setOptions options


{-| Makes a remotely fetched drop-down select field.

In addition to the common builders, the following are available:

  - `setDefault String`
  - `setOptions (RemoteData.RemoteData (HttpDetailed.Error String) (List Option.Option))`
  - `setPlaceholder String`
  - `setRemoteUrl String`
  - `setSelectablePlaceholder`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
httpSelect : String -> HttpSelectFieldProperties -> Field
httpSelect url_ =
    StringField_ << HttpSelectField << setRemoteUrl url_


{-| Makes a searchable select field, with options that are searchable.

In addition to the common builders, the following are available:

  - `setDefault String`
  - \`setOptions (List Option.Option)
  - `setPlaceholder String`
  - `setSelectablePlaceholder`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
searchableSelect : SearchableSelectFieldProperties -> Field
searchableSelect =
    StringField_ << SearchableSelectField


{-| Makes a remotely fetched drop-down searchable select field.

In addition to the common builders, the following are available:

  - `setDefault String`
  - `setOptions (RemoteData.RemoteData (HttpDetailed.Error String) (List Option.Option))`
  - `setPlaceholder String`
  - `setRemoteUrl String`
  - `setSelectablePlaceholder`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
httpSearchableSelect : String -> HttpSearchableSelectFieldProperties -> Field
httpSearchableSelect url_ =
    StringField_ << HttpSearchableSelectField << setRemoteUrl url_


{-| Makes a multi select field from a list of options.

In addition to the common builders, the following are available:

  - `setOptions (List Option.Option)`
  - `setPlaceholder String`

A list of options needs to be passed in, but setters passed in will override these.

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
multiSelect : List Option.Option -> MultiSelectFieldProperties {} -> Field
multiSelect options =
    MultiStringField_ << MultiSelectField << setOptions options


{-| Makes a searchable multi select field, with two categories of options: searchable and non-searchable. Neither category is mandatory, so make sure to set at least one for the field to be useful.

In addition to the common builders, the following are available:

  - `setOptions (List Option.Option)`
  - `setSearchableOptions (List Option.Option)`
  - `setPlaceholder String`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
searchableMultiSelect : SearchableMultiSelectFieldProperties -> Field
searchableMultiSelect =
    MultiStringField_ << SearchableMultiSelectField


{-| Makes a remotely fetched multi select field.

In addition to the common builders, the following are available:

  - `setOptions (List Option.Option)`
  - `setPlaceholder String`
  - `setRemoteUrl String`

Common builders:

  - `setIsRequired Required.IsRequired`
  - `setLabel String`
  - `setLabelExtraContent LabelExtraContent.LabelExtraContent`
  - `setWidth Width.Width`
  - `setEnabledBy String`
  - `setOrder Int`
  - `setDisabled`
  - `setHidden`
  - `setUnhiddenBy String`
  - `setHelperText String`
  - `setRequiredMessage String`

-}
multiHttpSelect : String -> MultiHttpSelectFieldProperties -> Field
multiHttpSelect url_ =
    MultiStringField_ << MultiHttpSelectField << setRemoteUrl url_



-- SETTERS


{-| -}
setIsRequired : Required.IsRequired -> FieldProperties a -> FieldProperties a
setIsRequired required field =
    { field | required = required }


{-| -}
setLabel : String -> FieldProperties a -> FieldProperties a
setLabel label field =
    { field | label = label }


{-| -}
setLabelExtraContent : LabelExtraContent.LabelExtraContent -> FieldProperties a -> FieldProperties a
setLabelExtraContent labelExtraContent field =
    { field | labelExtraContent = Just labelExtraContent }


{-| -}
setWidth : Width.Width -> { a | width : Width.Width } -> { a | width : Width.Width }
setWidth width field =
    { field | width = width }


{-| -}
setEnabledBy : String -> { a | enabledBy : Maybe String } -> { a | enabledBy : Maybe String }
setEnabledBy enabledBy field =
    { field | enabledBy = Just enabledBy }


{-| -}
setOrder : Int -> { a | order : Int } -> { a | order : Int }
setOrder order field =
    { field | order = order }


{-| -}
setDisabled : { a | disabled : Bool } -> { a | disabled : Bool }
setDisabled field =
    { field | disabled = True }


{-| -}
setHidden : { a | hidden : Bool } -> { a | hidden : Bool }
setHidden field =
    { field | hidden = True }


{-| Text shown under the input while it has no error. An error replaces it.
-}
setHelperText : String -> { a | helperText : Maybe String } -> { a | helperText : Maybe String }
setHelperText helperText field =
    { field | helperText = Just helperText }


{-| Replaces the default message shown when a required field is empty.
-}
setRequiredMessage : String -> { a | requiredMessage : Maybe String } -> { a | requiredMessage : Maybe String }
setRequiredMessage requiredMessage field =
    { field | requiredMessage = Just requiredMessage }


{-| Replaces the default message shown when a value is invalid (email, phone, url, date and
dates outside the min/max). Regex validation messages are not replaced.
-}
setInvalidMessage : String -> { a | invalidMessage : Maybe String } -> { a | invalidMessage : Maybe String }
setInvalidMessage invalidMessage field =
    { field | invalidMessage = Just invalidMessage }


{-| -}
setUnhiddenBy : String -> { a | unhiddenBy : Maybe String } -> { a | unhiddenBy : Maybe String }
setUnhiddenBy unhiddenBy field =
    { field | unhiddenBy = Just unhiddenBy }


{-| -}
setRegexValidation : List RegexValidation.RegexValidation -> SimpleFieldProperties -> SimpleFieldProperties
setRegexValidation regexValidation field =
    { field | regexValidation = regexValidation }


{-| -}
setForbiddenEmailDomains : List EmailFormat.ForbiddenDomain -> SimpleFieldProperties -> SimpleFieldProperties
setForbiddenEmailDomains forbiddenDomains field =
    { field
        | regexValidation =
            RegexValidation.fromSuffixConstraints <|
                List.map
                    (\forbiddenDomain -> ( forbiddenDomain.domain, forbiddenDomain.message ))
                    forbiddenDomains
    }


{-| -}
setTagsInputBar : String -> TagFieldProperties -> TagFieldProperties
setTagsInputBar inputBar field =
    { field | inputBar = inputBar }


{-| This shouldn't be exposed for safety purposes - make custom builders instead.
-}
setTipe : t -> FieldProperties { a | tipe : t } -> FieldProperties { a | tipe : t }
setTipe tipe field =
    { field | tipe = tipe }


{-| -}
setValue : v -> FieldProperties { a | value : v } -> FieldProperties { a | value : v }
setValue value field =
    { field | value = value }


{-| Renders the selected hex value as a label next to the colour picker.
-}
setShowHexValue : ColorFieldProperties -> ColorFieldProperties
setShowHexValue field =
    { field | showHexValue = True }


{-| -}
setDefault : d -> FieldProperties { a | default : Maybe d } -> FieldProperties { a | default : Maybe d }
setDefault default field =
    { field | default = Just default }


{-| -}
setOptions : o -> FieldProperties { a | options : o } -> FieldProperties { a | options : o }
setOptions options field =
    { field | options = options }


{-| Options shown instead of the base `options` when a condition on another field is met.
Currently only used by radio card; any field with `options` could adopt it.
-}
setConditionalOptions : c -> FieldProperties { a | conditionalOptions : c } -> FieldProperties { a | conditionalOptions : c }
setConditionalOptions conditionalOptions field =
    { field | conditionalOptions = conditionalOptions }


{-| -}
setPlaceholder : p -> FieldProperties { a | placeholder : p } -> FieldProperties { a | placeholder : p }
setPlaceholder placeholder field =
    { field | placeholder = placeholder }


{-| -}
setSelectablePlaceholder : FieldProperties { a | hasSelectablePlaceholder : Bool } -> FieldProperties { a | hasSelectablePlaceholder : Bool }
setSelectablePlaceholder field =
    { field | hasSelectablePlaceholder = True }


{-| Sentinel value used to represent the nullable option in an HttpSelectField.
When this value is selected, `encode` will produce `null` rather than a string.
-}
nullableOptionValue : String
nullableOptionValue =
    "__nullable__"


{-| -}
setNullableOptionLabel : String -> FieldProperties { a | nullableOptionLabel : Maybe String } -> FieldProperties { a | nullableOptionLabel : Maybe String }
setNullableOptionLabel label field =
    { field | nullableOptionLabel = Just label }


{-| -}
setRemoteUrl : String -> FieldProperties { a | url : String } -> FieldProperties { a | url : String }
setRemoteUrl url_ field =
    { field | url = url_ }


{-| -}
setSearchableOptions : List Option.Option -> SearchableMultiSelectFieldProperties -> SearchableMultiSelectFieldProperties
setSearchableOptions searchableOptions field =
    { field | searchableOptions = searchableOptions }


{-| Sets the selectable date range to be the last 120 years.
-}
setDateOfBirth : DateFieldProperties -> DateFieldProperties
setDateOfBirth =
    setTipe FieldType.dateOfBirth


{-| Sets the selectable date range to be the next 10 years.
-}
setDateFuture : DateFieldProperties -> DateFieldProperties
setDateFuture =
    setTipe FieldType.dateFuture


{-| Sets the selectable date range to be the last 120 years.
-}
setDatePast : DateFieldProperties -> DateFieldProperties
setDatePast =
    setTipe FieldType.datePast


{-| Sets the selectable date to be any range.
-}
setDateDefault : DateFieldProperties -> DateFieldProperties
setDateDefault =
    setTipe FieldType.dateDefault


{-| Sets the max selectable date range to specified absolute date in POSIX time.
-}
setMaxDate : Time.Posix -> DateFieldProperties -> DateFieldProperties
setMaxDate maxTime ({ tipe } as field) =
    setTipe { tipe | max = Just (FieldType.DateAbsolute maxTime) } field


{-| Sets the max selectable date range to specified interval relative to the current date.
For example, to select a max date 5 years from now, use:
`setMaxDateOffset ( TimeExtra.Year, 5 )`
-}
setMaxDateOffset : ( TimeExtra.Interval, Int ) -> DateFieldProperties -> DateFieldProperties
setMaxDateOffset offset ({ tipe } as field) =
    setTipe { tipe | max = Just (FieldType.DateOffset offset) } field


{-| Sets the max selectable date range to specified absolute date in POSIX time.
-}
setMinDate : Time.Posix -> DateFieldProperties -> DateFieldProperties
setMinDate minTime ({ tipe } as field) =
    setTipe { tipe | min = Just (FieldType.DateAbsolute minTime) } field


{-| Sets the max selectable date range to specified interval relative to the current date.
For example, to select a min date of 2 years ago, use:
`setMinDateOffset ( TimeExtra.Year, 2 )`
-}
setMinDateOffset : ( TimeExtra.Interval, Int ) -> DateFieldProperties -> DateFieldProperties
setMinDateOffset offset ({ tipe } as field) =
    setTipe { tipe | min = Just (FieldType.DateOffset offset) } field


{-| Requires the person to be at least this many years old today. Failing the check shows the
field's `invalidMessage`.
-}
setMinAge : Int -> DateFieldProperties -> DateFieldProperties
setMinAge years ({ tipe } as field) =
    setTipe { tipe | max = Just (FieldType.DateMinAge years) } field


{-| Requires the person to be no older than this many years (still this age until their next
birthday).
-}
setMaxAge : Int -> DateFieldProperties -> DateFieldProperties
setMaxAge years ({ tipe } as field) =
    setTipe { tipe | min = Just (FieldType.DateMaxAge years) } field


{-| Sets the max integer value.
-}
setMax : Int -> SimpleIntegerFieldProperties -> SimpleIntegerFieldProperties
setMax max field =
    { field | max = Just max }


{-| Sets the min integer value.
-}
setMin : Int -> SimpleIntegerFieldProperties -> SimpleIntegerFieldProperties
setMin min field =
    { field | min = Just min }


{-| Sets the min scale value
-}
setMinScale : Int -> LinearScaleFieldProperties -> LinearScaleFieldProperties
setMinScale min field =
    { field | min = min }


{-| Sets the max scale value
-}
setMaxScale : Int -> LinearScaleFieldProperties -> LinearScaleFieldProperties
setMaxScale max field =
    { field | max = max }


{-| Sets left label labels
-}
setLeftLabel : String -> LinearScaleFieldProperties -> LinearScaleFieldProperties
setLeftLabel leftLabel field =
    { field | leftLabel = Just leftLabel }


{-| Sets right label labels
-}
setRightLabel : String -> LinearScaleFieldProperties -> LinearScaleFieldProperties
setRightLabel rightLabel field =
    { field | rightLabel = Just rightLabel }


{-| -}
setDirection : Direction.Direction -> RadioFieldProperties -> RadioFieldProperties
setDirection direction field =
    { field | direction = direction }



-- DEFAULT


simpleDefault : SimpleFieldProperties
simpleDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , invalidMessage = Nothing
    , regexValidation = []
    , nullableOptionLabel = Nothing
    , placeholder = ""
    , tipe = FieldType.Text
    , value = ""
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, invalidMessage = Nothing
, regexValidation = []
, nullableOptionLabel = Nothing
, placeholder = ""
, tipe = FieldType.Text
, value = ""
}`
-}
textDefault : SimpleFieldProperties
textDefault =
    simpleDefault


{-| \`{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, invalidMessage = Nothing
, regexValidation = []
, nullableOptionLabel = Nothing
, placeholder = ""
, tipe = FieldType.Email
, value = ""
}\`
-}
emailDefault : SimpleFieldProperties
emailDefault =
    setTipe FieldType.Email <| simpleDefault


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, invalidMessage = Nothing
, regexValidation = []
, nullableOptionLabel = Nothing
, placeholder = ""
, tipe = FieldType.Url
, value = ""
}`
-}
urlDefault : SimpleFieldProperties
urlDefault =
    setTipe FieldType.Url <| simpleDefault


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, invalidMessage = Nothing
, regexValidation = []
, nullableOptionLabel = Nothing
, placeholder = ""
, tipe = FieldType.Phone
, value = ""
}`
-}
phoneDefault : SimpleFieldProperties
phoneDefault =
    setTipe FieldType.Phone <| simpleDefault


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, invalidMessage = Nothing
, regexValidation = []
, nullableOptionLabel = Nothing
, placeholder = ""
, tipe = FieldType.Time
, value = ""
}`
-}
timeDefault : SimpleFieldProperties
timeDefault =
    setTipe FieldType.Time <| simpleDefault


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = "#000000"
, showHexValue = False
}`
-}
colorDefault : ColorFieldProperties
colorDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = "#000000"
    , showHexValue = False
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, invalidMessage = Nothing
, regexValidation = []
, nullableOptionLabel = Nothing
, placeholder = ""
, tipe = FieldType.TextArea
, value = ""
}`
-}
textAreaDefault : SimpleFieldProperties
textAreaDefault =
    setTipe FieldType.TextArea <| simpleDefault


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, invalidMessage = Nothing
, tipe = { min = Nothing, max = Nothing }
, value = ""
, parsedDate = Nothing
}`
-}
dateDefault : DateFieldProperties
dateDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , invalidMessage = Nothing
    , tipe = FieldType.dateDefault
    , value = ""
    , parsedDate = Nothing
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Set.empty
, inputBar = ""
, placeholder = Nothing
}`
-}
tagDefault : TagFieldProperties
tagDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = Set.empty
    , inputBar = ""
    , placeholder = Nothing
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = False
, tipe = FieldType.Checkbox
}`
-}
checkboxDefault : CheckboxFieldProperties
checkboxDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = False
    , tipe = FieldType.Checkbox
    }


{-| `{ width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, checkboxes = []
, requiredMessage = Nothing
}`
-}
checkboxGroupDefault : CheckboxGroupFieldProperties
checkboxGroupDefault =
    { width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , checkboxes = []
    , requiredMessage = Nothing
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Nothing
}`
-}
radioBoolDefault : RadioBoolFieldProperties
radioBoolDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = Nothing
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Nothing
, default = Nothing
, options = [ RadioEnum.Yes, RadioEnum.No, RadioEnum.NA ]
}`
-}
radioEnumDefault : RadioEnumFieldProperties
radioEnumDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = Nothing
    , default = Nothing
    , options = [ RadioEnum.Yes, RadioEnum.No, RadioEnum.NA ]
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = ""
, default = Nothing
, options = []
, placeholder = ""
, hasSelectablePlaceholder = False
}`
-}
selectDefault : SelectFieldProperties {}
selectDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = ""
    , default = Nothing
    , options = []
    , placeholder = ""
    , hasSelectablePlaceholder = False
    , nullableOptionLabel = Nothing
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = ""
, url = ""
, default = Nothing
, options = RemoteData.NotAsked
, placeholder = ""
, hasSelectablePlaceholder = False
}`
-}
httpSelectDefault : HttpSelectFieldProperties
httpSelectDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = ""
    , url = ""
    , default = Nothing
    , options = RemoteData.NotAsked
    , placeholder = ""
    , hasSelectablePlaceholder = False
    , decoderForOptions = DecoderForOptions.default
    , nullableOptionLabel = Nothing
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Set.empty
, options = []
, placeholder = ""
, showDropdown = False
}`
-}
multiSelectDefault : MultiSelectFieldProperties {}
multiSelectDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = Set.empty
    , options = []
    , placeholder = ""
    , showDropdown = False
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Set.empty
, options = []
, placeholder = ""
, showDropdown = False
, searchableOptions = []
, searchInput = ""
}`
-}
searchableSelectDefault : SearchableSelectFieldProperties
searchableSelectDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = ""
    , default = Nothing
    , options = []
    , placeholder = ""
    , hasSelectablePlaceholder = False
    , showDropdown = False
    , searchInput = ""
    , nullableOptionLabel = Nothing
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = ""
, url = ""
, default = Nothing
, options = RemoteData.NotAsked
, placeholder = ""
, hasSelectablePlaceholder = False
, showDropdown = False
, searchInput = ""
}`
-}
httpSearchableSelectDefault : HttpSearchableSelectFieldProperties
httpSearchableSelectDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = ""
    , url = ""
    , default = Nothing
    , options = RemoteData.NotAsked
    , placeholder = ""
    , hasSelectablePlaceholder = False
    , showDropdown = False
    , searchInput = ""
    , decoderForOptions = DecoderForOptions.default
    , nullableOptionLabel = Nothing
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Set.empty
, options = []
, placeholder = ""
, showDropdown = False
, searchableOptions = []
, searchInput = ""
}`
-}
searchableMultiSelectDefault : SearchableMultiSelectFieldProperties
searchableMultiSelectDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = Set.empty
    , options = []
    , placeholder = ""
    , showDropdown = False
    , searchableOptions = []
    , searchInput = ""
    }


{-| \`{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Set.empty
, options = RemoteData.NotAsked
, placeholder = ""
, showDropdown = False
, url = ""
}\`
-}
multiHttpSelectDefault : MultiHttpSelectFieldProperties
multiHttpSelectDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = Set.empty
    , options = RemoteData.NotAsked
    , placeholder = ""
    , showDropdown = False
    , url = ""
    , decoderForOptions = DecoderForOptions.default
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = ""
, default = Nothing
, options = []
, direction = Direction.Column
}`
-}
radioDefault : RadioFieldProperties
radioDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = ""
    , default = Nothing
    , options = []
    , direction = Direction.Column
    }


{-| -}
radioCardDefault : RadioCardFieldProperties
radioCardDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = ""
    , default = Nothing
    , options = []
    , conditionalOptions = []
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Nothing
, min = Nothing
, max = Nothing
}`
-}
integerDefault : SimpleIntegerFieldProperties
integerDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = Nothing
    , min = Nothing
    , max = Nothing
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Nothing
, min = Just 18
, max = Just 99
}`
-}
ageDefault : SimpleIntegerFieldProperties
ageDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = Nothing
    , min = FieldType.minAgeDefault
    , max = FieldType.maxAgeDefault
    }


{-| `{ required = Required.No
, label = ""
, labelExtraContent = Nothing
, width = Width.FullSize
, enabledBy = Nothing
, order = 0
, disabled = False
, hidden = False
, unhiddenBy = Nothing
, helperText = Nothing
, requiredMessage = Nothing
, value = Nothing
, minValue = 1
, maxValue = 5
, leftLabel = Nothing
, rightLabel = Nothing
}`
-}
linearScaleDefault : LinearScaleFieldProperties
linearScaleDefault =
    { required = Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = Width.FullSize
    , enabledBy = Nothing
    , order = 0
    , disabled = False
    , hidden = False
    , unhiddenBy = Nothing
    , helperText = Nothing
    , requiredMessage = Nothing
    , value = Nothing
    , min = 1
    , max = 5
    , leftLabel = Nothing
    , rightLabel = Nothing
    }



-- TYPES


{-| -}
type Field
    = StringField_ StringField
    | MultiStringField_ MultiStringField
    | BoolField_ BoolField
    | IntegerField_ IntegerField
    | GroupField_ GroupField


{-| -}
type StringField
    = SimpleField SimpleFieldProperties
    | DateField DateFieldProperties
    | SelectField (SelectFieldProperties {})
    | SearchableSelectField SearchableSelectFieldProperties
    | HttpSelectField HttpSelectFieldProperties
    | HttpSearchableSelectField HttpSearchableSelectFieldProperties
    | RadioField RadioFieldProperties
    | RadioCardField RadioCardFieldProperties
    | ColorField ColorFieldProperties


{-| -}
type BoolField
    = CheckboxField CheckboxFieldProperties
    | RadioBoolField RadioBoolFieldProperties
    | RadioEnumField RadioEnumFieldProperties


{-| -}
type GroupField
    = CheckboxGroupField CheckboxGroupFieldProperties


{-| -}
type IntegerField
    = SimpleIntegerField SimpleIntegerFieldProperties
    | LinearScaleField LinearScaleFieldProperties


{-| -}
type MultiStringField
    = MultiSelectField (MultiSelectFieldProperties {})
    | SearchableMultiSelectField SearchableMultiSelectFieldProperties
    | MultiHttpSelectField MultiHttpSelectFieldProperties
    | TagField TagFieldProperties


{-| -}
type alias FieldProperties a =
    { a
        | required : Required.IsRequired
        , label : String
        , labelExtraContent : Maybe LabelExtraContent.LabelExtraContent
        , width : Width.Width
        , enabledBy : Maybe String
        , order : Int
        , disabled : Bool
        , hidden : Bool
        , unhiddenBy : Maybe String
        , helperText : Maybe String
        , requiredMessage : Maybe String
    }


{-| Base properties shared by every group field. Unlike `FieldProperties`, a group has no
`required`, `label` or `labelExtraContent` of its own.
-}
type alias GroupFieldProperties a =
    { a
        | width : Width.Width
        , enabledBy : Maybe String
        , order : Int
        , disabled : Bool
        , hidden : Bool
        , unhiddenBy : Maybe String
        , helperText : Maybe String
    }


{-| -}
type alias GroupCheckbox =
    { key : String
    , label : String
    , required : Required.IsRequired
    , tipe : Maybe GroupCheckboxType.GroupCheckboxType
    , value : Bool
    }


{-| A group of checkboxes sharing one error message. `requiredMessage` replaces the default
error shown when any required checkbox is unchecked.
-}
type alias CheckboxGroupFieldProperties =
    GroupFieldProperties { checkboxes : List GroupCheckbox, requiredMessage : Maybe String }


{-| -}
type alias CommonFieldProperties =
    FieldProperties {}


{-| -}
type alias StringFieldProperties a =
    FieldProperties
        { a
            | value : String
        }


{-| -}
type alias TagFieldProperties =
    MultiStringFieldProperties
        { inputBar : String
        , placeholder : Maybe String
        }


{-| -}
type alias SimpleFieldProperties =
    StringFieldProperties
        { tipe : FieldType.SimpleFieldType
        , invalidMessage : Maybe String
        , regexValidation : List RegexValidation.RegexValidation
        , nullableOptionLabel : Maybe String
        , placeholder : String
        }


{-| -}
type alias ColorFieldProperties =
    StringFieldProperties
        { showHexValue : Bool
        }


{-| -}
type alias DateFieldProperties =
    StringFieldProperties
        { tipe : FieldType.DateFieldType
        , invalidMessage : Maybe String
        , parsedDate : Maybe Time.Posix
        }


{-| -}
type alias SelectFieldProperties a =
    StringFieldProperties
        { a
            | default : Maybe String
            , options : List Option.Option
            , placeholder : String
            , hasSelectablePlaceholder : Bool
            , nullableOptionLabel : Maybe String
        }


{-| -}
type alias SearchableSelectFieldProperties =
    SelectFieldProperties
        { showDropdown : Bool
        , searchInput : String
        }


{-| -}
type alias HttpSelectFieldProperties =
    StringFieldProperties
        { url : String
        , default : Maybe String
        , options : RemoteData.RemoteData (HttpDetailed.Error String) (List Option.Option)
        , placeholder : String
        , hasSelectablePlaceholder : Bool
        , decoderForOptions : DecoderForOptions
        , nullableOptionLabel : Maybe String
        }


{-| -}
type alias HttpSearchableSelectFieldProperties =
    StringFieldProperties
        { url : String
        , default : Maybe String
        , options : RemoteData.RemoteData (HttpDetailed.Error String) (List Option.Option)
        , placeholder : String
        , hasSelectablePlaceholder : Bool
        , showDropdown : Bool
        , searchInput : String
        , decoderForOptions : DecoderForOptions
        , nullableOptionLabel : Maybe String
        }


{-| -}
type alias MultiStringFieldProperties a =
    FieldProperties { a | value : Set.Set String }


{-| -}
type alias MultiSelectFieldProperties a =
    MultiStringFieldProperties
        { a
            | placeholder : String
            , showDropdown : Bool
            , options : List Option.Option
        }


{-| -}
type alias SearchableMultiSelectFieldProperties =
    MultiSelectFieldProperties
        { searchableOptions : List Option.Option
        , searchInput : String
        }


{-| -}
type alias MultiHttpSelectFieldProperties =
    MultiStringFieldProperties
        { placeholder : String
        , showDropdown : Bool
        , url : String
        , options : RemoteData.RemoteData (HttpDetailed.Error String) (List Option.Option)
        , decoderForOptions : DecoderForOptions
        }


{-| -}
type alias RadioCardFieldProperties =
    StringFieldProperties { default : Maybe String, options : List RadioCardOption.RadioCardOption, conditionalOptions : List (ConditionalOptions.ConditionalOptions RadioCardOption.RadioCardOption) }


{-| -}
type alias RadioFieldProperties =
    StringFieldProperties { default : Maybe String, options : List Option.Option, direction : Direction.Direction }


{-| -}
type alias BoolFieldProperties a =
    FieldProperties { a | value : Bool }


{-| -}
type alias CheckboxFieldProperties =
    BoolFieldProperties { tipe : FieldType.CheckboxFieldType }


{-| -}
type alias RadioEnumFieldProperties =
    FieldProperties { value : Maybe RadioEnum.Value, default : Maybe RadioEnum.Value, options : List RadioEnum.Value }


{-| -}
type alias RadioBoolFieldProperties =
    FieldProperties { value : Maybe Bool }


{-| -}
type alias IntegerFieldProperties a =
    FieldProperties
        { a
            | value : Maybe Int
        }


{-| -}
type alias SimpleIntegerFieldProperties =
    IntegerFieldProperties { min : Maybe Int, max : Maybe Int }


{-| -}
type alias LinearScaleFieldProperties =
    IntegerFieldProperties { min : Int, max : Int, leftLabel : Maybe String, rightLabel : Maybe String }


{-| -}
getProperties : Field -> CommonFieldProperties
getProperties field =
    case field of
        StringField_ stringProperties ->
            getStringProperties stringProperties
                |> getCommonProperties

        MultiStringField_ multiStringProperties ->
            getMultiStringProperties multiStringProperties
                |> getCommonProperties

        BoolField_ (CheckboxField properties) ->
            getCommonProperties properties

        BoolField_ (RadioBoolField properties) ->
            getCommonProperties properties

        BoolField_ (RadioEnumField properties) ->
            getCommonProperties properties

        IntegerField_ (SimpleIntegerField properties) ->
            getCommonProperties properties

        IntegerField_ (LinearScaleField properties) ->
            getCommonProperties properties

        GroupField_ (CheckboxGroupField properties) ->
            getGroupCommonProperties properties


getGroupCommonProperties : CheckboxGroupFieldProperties -> CommonFieldProperties
getGroupCommonProperties { width, enabledBy, order, disabled, hidden, unhiddenBy, helperText, requiredMessage, checkboxes } =
    { required =
        if List.any (\checkbox_ -> checkbox_.required == Required.Yes) checkboxes then
            Required.Yes

        else
            Required.No
    , label = ""
    , labelExtraContent = Nothing
    , width = width
    , enabledBy = enabledBy
    , order = order
    , disabled = disabled
    , hidden = hidden
    , unhiddenBy = unhiddenBy
    , helperText = helperText
    , requiredMessage = requiredMessage
    }


getCommonProperties : FieldProperties a -> CommonFieldProperties
getCommonProperties { required, label, labelExtraContent, width, enabledBy, order, disabled, hidden, unhiddenBy, helperText, requiredMessage } =
    { required = required
    , label = label
    , labelExtraContent = labelExtraContent
    , width = width
    , enabledBy = enabledBy
    , order = order
    , disabled = disabled
    , hidden = hidden
    , unhiddenBy = unhiddenBy
    , helperText = helperText
    , requiredMessage = requiredMessage
    }


getStringProperties : StringField -> FieldProperties { value : String }
getStringProperties field =
    case field of
        HttpSelectField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        SimpleField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        DateField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        SelectField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        SearchableSelectField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        HttpSearchableSelectField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        RadioField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        RadioCardField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        ColorField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }


{-| -}
getMultiStringProperties : MultiStringField -> FieldProperties { value : Set.Set String }
getMultiStringProperties field =
    case field of
        MultiHttpSelectField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        MultiSelectField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        SearchableMultiSelectField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }

        TagField { required, label, labelExtraContent, width, enabledBy, order, value, disabled, hidden, unhiddenBy, helperText, requiredMessage } ->
            { required = required
            , label = label
            , labelExtraContent = labelExtraContent
            , width = width
            , enabledBy = enabledBy
            , order = order
            , value = value
            , disabled = disabled
            , hidden = hidden
            , unhiddenBy = unhiddenBy
            , helperText = helperText
            , requiredMessage = requiredMessage
            }


{-| Keep existing field if the value is Nothing
-}
maybeUpdateStringValue : Maybe String -> Field -> Field
maybeUpdateStringValue maybeValue field =
    Maybe.map (\str -> updateStringValue str field) maybeValue
        |> Maybe.withDefault field


{-| -}
updateStringValue : String -> Field -> Field
updateStringValue =
    genericUpdateStringField updateStringValue_


{-| -}
updateStringDisabled : Bool -> Field -> Field
updateStringDisabled =
    let
        updateStringDisabled_ : Bool -> StringField -> StringField
        updateStringDisabled_ value field =
            case field of
                SimpleField properties ->
                    SimpleField { properties | disabled = value }

                DateField properties ->
                    DateField { properties | disabled = value }

                SelectField properties ->
                    SelectField { properties | disabled = value }

                SearchableSelectField properties ->
                    SearchableSelectField { properties | disabled = value }

                HttpSelectField properties ->
                    HttpSelectField { properties | disabled = value }

                HttpSearchableSelectField properties ->
                    HttpSearchableSelectField { properties | disabled = value }

                RadioField properties ->
                    RadioField { properties | disabled = value }

                RadioCardField properties ->
                    RadioCardField { properties | disabled = value }

                ColorField properties ->
                    ColorField { properties | disabled = value }
    in
    genericUpdateStringField updateStringDisabled_


{-| -}
updateParsedDateValue : Time.Posix -> StringField -> StringField
updateParsedDateValue value stringField =
    case stringField of
        DateField properties ->
            DateField { properties | parsedDate = Just value }

        _ ->
            stringField


genericUpdateStringField : (a -> StringField -> StringField) -> a -> Field -> Field
genericUpdateStringField f value field =
    case field of
        StringField_ (SearchableSelectField properties) ->
            StringField_ (f value (SearchableSelectField properties))
                |> updateShowDropdown False

        StringField_ (HttpSearchableSelectField properties) ->
            StringField_ (f value (HttpSearchableSelectField properties))
                |> updateShowDropdown False

        StringField_ stringField ->
            StringField_ <| f value stringField

        _ ->
            field


{-| -}
updateMultiStringOption : Option.Option -> Bool -> Field -> Field
updateMultiStringOption option checked field =
    let
        update properties =
            { properties
                | value =
                    if checked then
                        Set.insert option.value properties.value

                    else
                        Set.remove option.value properties.value
            }
    in
    case field of
        MultiStringField_ (MultiSelectField properties) ->
            MultiStringField_ <| MultiSelectField (update properties)

        MultiStringField_ (SearchableMultiSelectField properties) ->
            MultiStringField_ <| SearchableMultiSelectField (update properties)

        MultiStringField_ (MultiHttpSelectField properties) ->
            MultiStringField_ <| MultiHttpSelectField (update properties)

        MultiStringField_ (TagField properties) ->
            MultiStringField_ <| TagField (update properties)

        StringField_ stringfield ->
            StringField_ (updateStringValue_ option.value stringfield)
                |> updateShowDropdown False

        _ ->
            field


{-| -}
updateSearchableSelectInput : String -> Field -> Field
updateSearchableSelectInput input_ field =
    case field of
        StringField_ (SearchableSelectField properties) ->
            StringField_ (SearchableSelectField { properties | searchInput = input_ })

        StringField_ (HttpSearchableSelectField properties) ->
            StringField_ (HttpSearchableSelectField { properties | searchInput = input_ })

        MultiStringField_ (SearchableMultiSelectField properties) ->
            MultiStringField_ (SearchableMultiSelectField { properties | searchInput = input_ })

        _ ->
            field


{-| The types set on the checkboxes of a checkbox group, in order. Empty for any other field.
-}
getCheckboxGroupTypes : Field -> List GroupCheckboxType.GroupCheckboxType
getCheckboxGroupTypes field =
    case field of
        GroupField_ (CheckboxGroupField { checkboxes }) ->
            List.filterMap .tipe checkboxes

        _ ->
            []


{-| -}
getBoolProperties : Field -> Maybe Bool
getBoolProperties field =
    case field of
        BoolField_ (CheckboxField { value }) ->
            Just value

        BoolField_ (RadioBoolField { value }) ->
            value

        _ ->
            Nothing


{-| -}
resetValueToDefault : Field -> Field
resetValueToDefault field =
    case field of
        StringField_ (HttpSelectField properties) ->
            StringField_ <| HttpSelectField { properties | value = properties.default |> Maybe.withDefault httpSelectDefault.value }

        StringField_ (SimpleField properties) ->
            StringField_ <| SimpleField { properties | value = simpleDefault.value }

        StringField_ (DateField properties) ->
            StringField_ <| DateField { properties | value = dateDefault.value, parsedDate = dateDefault.parsedDate }

        StringField_ (SelectField properties) ->
            StringField_ <| SelectField { properties | value = properties.default |> Maybe.withDefault selectDefault.value }

        StringField_ (SearchableSelectField properties) ->
            StringField_ <| SearchableSelectField { properties | value = properties.default |> Maybe.withDefault selectDefault.value, searchInput = searchableSelectDefault.searchInput }

        StringField_ (HttpSearchableSelectField properties) ->
            StringField_ <| HttpSearchableSelectField { properties | value = properties.default |> Maybe.withDefault selectDefault.value, searchInput = httpSearchableSelectDefault.searchInput }

        StringField_ (RadioField properties) ->
            StringField_ <| RadioField { properties | value = properties.default |> Maybe.withDefault radioDefault.value }

        StringField_ (RadioCardField properties) ->
            StringField_ <| RadioCardField { properties | value = properties.default |> Maybe.withDefault radioCardDefault.value }

        StringField_ (ColorField properties) ->
            StringField_ <| ColorField { properties | value = colorDefault.value }

        MultiStringField_ (MultiHttpSelectField properties) ->
            MultiStringField_ <| MultiHttpSelectField { properties | value = multiHttpSelectDefault.value }

        MultiStringField_ (MultiSelectField properties) ->
            MultiStringField_ <| MultiSelectField { properties | value = multiSelectDefault.value }

        MultiStringField_ (SearchableMultiSelectField properties) ->
            MultiStringField_ <| SearchableMultiSelectField { properties | value = searchableMultiSelectDefault.value, searchInput = searchableMultiSelectDefault.searchInput }

        MultiStringField_ (TagField properties) ->
            MultiStringField_ <| TagField { properties | value = tagDefault.value, inputBar = tagDefault.inputBar }

        BoolField_ (CheckboxField properties) ->
            BoolField_ (CheckboxField { properties | value = checkboxDefault.value })

        BoolField_ (RadioBoolField properties) ->
            BoolField_ (RadioBoolField { properties | value = radioBoolDefault.value })

        BoolField_ (RadioEnumField properties) ->
            BoolField_ (RadioEnumField { properties | value = radioEnumDefault.value })

        IntegerField_ (SimpleIntegerField properties) ->
            IntegerField_ (SimpleIntegerField { properties | value = integerDefault.value })

        IntegerField_ (LinearScaleField properties) ->
            IntegerField_ (LinearScaleField { properties | value = linearScaleDefault.value })

        GroupField_ (CheckboxGroupField properties) ->
            GroupField_ (CheckboxGroupField { properties | checkboxes = List.map (\checkbox_ -> { checkbox_ | value = False }) properties.checkboxes })


{-| -}
updateBoolValue : Bool -> Field -> Field
updateBoolValue value field =
    case field of
        BoolField_ boolField ->
            BoolField_ <| updateCheckboxValue_ value boolField

        _ ->
            field


{-| Sets the value of the checkbox with the given key inside a checkbox group.
-}
updateCheckboxGroupValue : String -> Bool -> Field -> Field
updateCheckboxGroupValue checkboxKey value field =
    case field of
        GroupField_ (CheckboxGroupField properties) ->
            GroupField_
                (CheckboxGroupField
                    { properties
                        | checkboxes =
                            List.map
                                (\checkbox_ ->
                                    if checkbox_.key == checkboxKey then
                                        { checkbox_ | value = value }

                                    else
                                        checkbox_
                                )
                                properties.checkboxes
                    }
                )

        _ ->
            field


{-| -}
updateRadioEnumValue : Maybe RadioEnum.Value -> Field -> Field
updateRadioEnumValue value field =
    case field of
        BoolField_ boolField ->
            BoolField_ <| updateRadioEnumValue_ value boolField

        _ ->
            field


{-| -}
updateRadioBoolValue : Maybe Bool -> Field -> Field
updateRadioBoolValue value field =
    case field of
        BoolField_ boolField ->
            BoolField_ <| updateRadioBoolValue_ value boolField

        _ ->
            field


{-| -}
updateIntegerValue : String -> Field -> Field
updateIntegerValue value field =
    case field of
        IntegerField_ integerField ->
            IntegerField_ <| updateIntegerValue_ (String.toInt value) integerField

        _ ->
            field


{-| -}
updateTagsValue : Bool -> String -> Field -> Field
updateTagsValue addTag value field =
    case field of
        MultiStringField_ multiStringField ->
            MultiStringField_ <| updateTagsValue_ addTag value multiStringField

        _ ->
            field


{-| -}
updateTagsInputBarValue : String -> Field -> Field
updateTagsInputBarValue input_ field =
    case field of
        MultiStringField_ (TagField properties) ->
            MultiStringField_ (TagField { properties | inputBar = input_ })

        _ ->
            field


{-| -}
updateShowDropdown : Bool -> Field -> Field
updateShowDropdown showDropdown field =
    case field of
        StringField_ (SearchableSelectField properties) ->
            StringField_ (SearchableSelectField { properties | showDropdown = showDropdown })

        StringField_ (HttpSearchableSelectField properties) ->
            StringField_ (HttpSearchableSelectField { properties | showDropdown = showDropdown })

        MultiStringField_ (MultiSelectField properties) ->
            MultiStringField_ (MultiSelectField { properties | showDropdown = showDropdown })

        MultiStringField_ (SearchableMultiSelectField properties) ->
            MultiStringField_ (SearchableMultiSelectField { properties | showDropdown = showDropdown })

        MultiStringField_ (MultiHttpSelectField properties) ->
            MultiStringField_ (MultiHttpSelectField { properties | showDropdown = showDropdown })

        _ ->
            field


{-| -}
updateStringValue_ : String -> StringField -> StringField
updateStringValue_ value field =
    case field of
        SimpleField properties ->
            SimpleField { properties | value = value }

        DateField properties ->
            DateField { properties | value = value }

        SelectField properties ->
            SelectField { properties | value = value }

        SearchableSelectField properties ->
            SearchableSelectField { properties | value = value }

        HttpSelectField properties ->
            HttpSelectField { properties | value = value }

        HttpSearchableSelectField properties ->
            HttpSearchableSelectField { properties | value = value }

        RadioField properties ->
            RadioField { properties | value = value }

        RadioCardField properties ->
            RadioCardField { properties | value = value }

        ColorField properties ->
            ColorField { properties | value = value }


{-| -}
updateMultiStringValue_ : Set.Set String -> MultiStringField -> MultiStringField
updateMultiStringValue_ value field =
    case field of
        MultiSelectField properties ->
            MultiSelectField { properties | value = value }

        SearchableMultiSelectField properties ->
            SearchableMultiSelectField { properties | value = value }

        MultiHttpSelectField properties ->
            MultiHttpSelectField { properties | value = value }

        TagField properties ->
            TagField { properties | value = value }


{-| -}
updateCheckboxValue_ : Bool -> BoolField -> BoolField
updateCheckboxValue_ value field =
    case field of
        CheckboxField properties ->
            CheckboxField { properties | value = value }

        _ ->
            field


{-| -}
updateRadioBoolValue_ : Maybe Bool -> BoolField -> BoolField
updateRadioBoolValue_ value field =
    case field of
        RadioBoolField properties ->
            RadioBoolField { properties | value = value }

        _ ->
            field


{-| -}
updateRadioEnumValue_ : Maybe RadioEnum.Value -> BoolField -> BoolField
updateRadioEnumValue_ value field =
    case field of
        RadioEnumField properties ->
            RadioEnumField { properties | value = value }

        _ ->
            field


{-| -}
updateIntegerValue_ : Maybe Int -> IntegerField -> IntegerField
updateIntegerValue_ value field =
    case field of
        SimpleIntegerField properties ->
            SimpleIntegerField { properties | value = value }

        LinearScaleField properties ->
            LinearScaleField { properties | value = value }


{-| -}
updateTagsValue_ : Bool -> String -> MultiStringField -> MultiStringField
updateTagsValue_ addTag value field =
    case ( field, String.isEmpty value, addTag ) of
        ( TagField properties, False, True ) ->
            TagField
                { properties
                    | value = Set.insert value properties.value
                    , inputBar = ""
                }

        ( TagField properties, False, False ) ->
            TagField { properties | value = Set.remove value properties.value }

        _ ->
            field


{-| -}
updateRemoteOptions : RemoteData.RemoteData (HttpDetailed.Error String) (List Option.Option) -> Field -> Field
updateRemoteOptions options field =
    case field of
        StringField_ (HttpSelectField properties) ->
            StringField_ (HttpSelectField { properties | options = options })

        StringField_ (HttpSearchableSelectField properties) ->
            StringField_ (HttpSearchableSelectField { properties | options = options })

        _ ->
            field


{-| -}
getLabel : Field -> String
getLabel =
    getProperties >> .label


{-| -}
getLabelExtraContent : Field -> Maybe LabelExtraContent.LabelExtraContent
getLabelExtraContent =
    getProperties >> .labelExtraContent


{-| -}
getEnabledBy : Field -> Maybe String
getEnabledBy =
    getProperties >> .enabledBy


{-| -}
getHelperText : Field -> Maybe String
getHelperText =
    getProperties >> .helperText


{-| -}
getRequiredMessage : Field -> Maybe String
getRequiredMessage =
    getProperties >> .requiredMessage


{-| Only simple (email, phone, url...) and date fields have an invalid message.
-}
getInvalidMessage : StringField -> Maybe String
getInvalidMessage field =
    case field of
        SimpleField { invalidMessage } ->
            invalidMessage

        DateField { invalidMessage } ->
            invalidMessage

        _ ->
            Nothing


{-| -}
getUnhiddenBy : Field -> Maybe String
getUnhiddenBy =
    getProperties >> .unhiddenBy


{-| -}
getStringValue_ : StringField -> String
getStringValue_ =
    getStringProperties >> .value


{-| -}
getParsedDateValue_ : StringField -> Maybe Time.Posix
getParsedDateValue_ field =
    case field of
        DateField props ->
            props.parsedDate

        _ ->
            Nothing


{-| -}
getMultiStringValue_ : MultiStringField -> Set.Set String
getMultiStringValue_ =
    getMultiStringProperties >> .value


{-| -}
getStringValue : Field -> Maybe String
getStringValue field =
    case field of
        StringField_ f ->
            Just (getStringValue_ f)

        _ ->
            Nothing


{-| -}
getIntegerValue : Field -> Maybe Int
getIntegerValue field =
    case field of
        IntegerField_ (SimpleIntegerField { value }) ->
            value

        IntegerField_ (LinearScaleField { value }) ->
            value

        _ ->
            Nothing


{-| -}
isRequired : Field -> Required.IsRequired
isRequired =
    getProperties >> .required


{-| -}
isCheckbox : Field -> Bool
isCheckbox field =
    case field of
        BoolField_ (CheckboxField _) ->
            True

        _ ->
            False


{-| -}
isCheckboxGroup : Field -> Bool
isCheckboxGroup field =
    case field of
        GroupField_ (CheckboxGroupField _) ->
            True

        _ ->
            False


{-| Span label for fields where the label describes a group of inputs.
Labels can only reference labelable elements e.g. inputs, not divs.
The group's `aria-labelledby` points at this span's id (the field key), so radio groups need it.
-}
isSpanLabel : Field -> Bool
isSpanLabel field =
    case field of
        StringField_ (RadioField _) ->
            True

        StringField_ (RadioCardField _) ->
            True

        BoolField_ (RadioEnumField _) ->
            True

        BoolField_ (RadioBoolField _) ->
            True

        _ ->
            False


{-| -}
getType : Field -> FieldType.FieldType
getType field =
    case field of
        StringField_ stringField ->
            FieldType.StringType <| getStringType stringField

        MultiStringField_ multiStringField ->
            FieldType.MultiStringType <| getMultiStringType multiStringField

        BoolField_ (CheckboxField { tipe }) ->
            FieldType.BoolType (FieldType.CheckboxType tipe)

        BoolField_ (RadioBoolField _) ->
            FieldType.BoolType FieldType.RadioBool

        BoolField_ (RadioEnumField _) ->
            FieldType.BoolType FieldType.RadioEnum

        IntegerField_ (SimpleIntegerField _) ->
            FieldType.IntegerType FieldType.SimpleInteger

        IntegerField_ (LinearScaleField _) ->
            FieldType.IntegerType FieldType.LinearScale

        GroupField_ (CheckboxGroupField _) ->
            FieldType.GroupType FieldType.CheckboxGroup


{-| -}
getStringType : StringField -> FieldType.StringFieldType
getStringType field =
    case field of
        SimpleField properties ->
            FieldType.SimpleType properties.tipe

        DateField properties ->
            FieldType.DateType properties.tipe

        SelectField _ ->
            FieldType.Select

        SearchableSelectField _ ->
            FieldType.SearchableSelect

        HttpSelectField _ ->
            FieldType.HttpSelect

        HttpSearchableSelectField _ ->
            FieldType.HttpSearchableSelect

        RadioField _ ->
            FieldType.Radio

        RadioCardField _ ->
            FieldType.RadioCard

        ColorField _ ->
            FieldType.Color


getMultiStringType : MultiStringField -> FieldType.MultiStringFieldType
getMultiStringType field =
    case field of
        MultiSelectField _ ->
            FieldType.MultiSelect

        MultiHttpSelectField _ ->
            FieldType.MultiHttpSelect

        SearchableMultiSelectField _ ->
            FieldType.SearchableMultiSelect

        TagField _ ->
            FieldType.Tags


{-| -}
getOrder : Field -> Int
getOrder =
    getProperties >> .order


{-| -}
getUrl : Field -> Maybe String
getUrl field =
    case field of
        StringField_ (HttpSelectField properties) ->
            Just properties.url

        StringField_ (HttpSearchableSelectField properties) ->
            Just properties.url

        MultiStringField_ (MultiHttpSelectField properties) ->
            Just properties.url

        _ ->
            Nothing


{-| -}
getMin : Time.Posix -> Field -> Maybe String
getMin t field =
    case field of
        StringField_ (DateField { tipe }) ->
            tipe.min |> Maybe.map (FieldType.dateConfigToString t)

        IntegerField_ (SimpleIntegerField { min }) ->
            min |> Maybe.map String.fromInt

        _ ->
            Nothing


{-| -}
getMax : Time.Posix -> Field -> Maybe String
getMax t field =
    case field of
        StringField_ (DateField { tipe }) ->
            tipe.max |> Maybe.map (FieldType.dateConfigToString t)

        IntegerField_ (SimpleIntegerField { max }) ->
            max |> Maybe.map String.fromInt

        _ ->
            Nothing


{-| -}
getDecoderForOptions : Field -> Maybe DecoderForOptions.DecoderForOptions
getDecoderForOptions field =
    case field of
        StringField_ (HttpSelectField properties) ->
            Just properties.decoderForOptions

        StringField_ (HttpSearchableSelectField properties) ->
            Just properties.decoderForOptions

        MultiStringField_ (MultiHttpSelectField properties) ->
            Just properties.decoderForOptions

        _ ->
            Nothing


{-| -}
encode : Field -> Encode.Value
encode field =
    case field of
        StringField_ stringField ->
            let
                trimmed =
                    String.trim (getStringValue_ stringField)
            in
            if String.isEmpty trimmed && isRequired field == Required.Nullable then
                Encode.null

            else if getStringValue_ stringField == nullableOptionValue then
                Encode.null

            else
                Encode.string <| getStringValue_ stringField

        MultiStringField_ multiStringField ->
            multiStringField
                |> (getMultiStringProperties >> .value)
                |> Set.toList
                |> Encode.list Encode.string

        BoolField_ (CheckboxField { value }) ->
            Encode.bool value

        BoolField_ (RadioEnumField { value }) ->
            EncodeExtra.maybe Encode.bool (RadioEnum.toBool value)

        BoolField_ (RadioBoolField { value }) ->
            EncodeExtra.maybe Encode.bool value

        IntegerField_ (SimpleIntegerField { value }) ->
            EncodeExtra.maybe Encode.int value

        IntegerField_ (LinearScaleField { value }) ->
            EncodeExtra.maybe Encode.int value

        GroupField_ (CheckboxGroupField { checkboxes }) ->
            Encode.object (List.map (\checkbox_ -> ( checkbox_.key, Encode.bool checkbox_.value )) checkboxes)


{-| -}
dictFieldKey : String -> Maybe ( String, String )
dictFieldKey fieldKey =
    case String.split "." fieldKey of
        [ newFieldKey, key ] ->
            Just ( newFieldKey, key )

        _ ->
            Nothing
