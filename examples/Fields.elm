module Fields exposing (..)

import Dict
import Form.Field as FormField
import Form.Field.Condition as Condition
import Form.Field.Direction as Direction
import Form.Field.GroupCheckboxType as GroupCheckboxType
import Form.Field.RadioCardOption as RadioCardOption
import Form.Field.Required as IsRequired
import Form.Field.Width as Width
import Form.Fields as FormFields
import Regex
import RemoteData
import Set
import Time


fields : FormFields.Fields
fields =
    let
        markdownLabelExtraContent : String
        markdownLabelExtraContent =
            """
- Car
- Bike
- Bus
- Train
            """
    in
    [ \order ->
        ( "Uneditable"
        , FormField.textDefault
            |> FormField.setLabel "Uneditable Field"
            |> FormField.setOrder order
            |> FormField.setDisabled
            |> FormField.text
        )
    , \order ->
        ( "not a valid email field"
        , FormField.emailDefault
            |> FormField.setLabel "Not relevant Email Address"
            |> FormField.setOrder order
            |> FormField.setDisabled
            |> FormField.email
        )
    , \order ->
        ( "name"
        , FormField.textDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Full Name"
            |> FormField.setOrder order
            |> FormField.setRegexValidation
                [ { pattern = Regex.fromString "\\b[A-Z][a-z]* [A-Z][a-z]*( [A-Z])?\\b" |> Maybe.withDefault Regex.never
                  , message = "Please enter your full name"
                  }
                ]
            |> FormField.text
        )
    , \order ->
        ( "email"
          -- forbid emails from bigcompany.com or bigorganisation.org
        , FormField.emailDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Email Address"
            |> FormField.setHelperText "We will only use this to contact you"
            |> FormField.setRequiredMessage "Please enter your email address"
            |> FormField.setInvalidMessage "That doesn't look like an email address, e.g. name@example.com"
            |> FormField.setOrder order
            |> FormField.setForbiddenEmailDomains
                [ { domain = "bigcompany.com"
                  , message = "Please don't use the company email address"
                  }
                , { domain = "bigorganisation.org"
                  , message = "Please don't use the organisation email address"
                  }
                ]
            |> FormField.email
        )
    , \order ->
        ( "phone"
        , FormField.phoneDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Phone"
            |> FormField.setOrder order
            |> FormField.phone
        )
    , \order ->
        ( "time"
        , FormField.timeDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Time"
            |> FormField.setOrder order
            |> FormField.time
        )
    , \order ->
        ( "color"
        , FormField.colorDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Favourite Colour"
            |> FormField.setValue "#3273dc"
            |> FormField.setShowHexValue
            |> FormField.setOrder order
            |> FormField.color
        )
    , \order ->
        ( "age"
        , FormField.integerDefault
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "Age"
            |> FormField.setMin 0
            |> FormField.setMax 100
            |> FormField.setOrder order
            |> FormField.integer
        )
    , \order ->
        ( "linearScale"
        , FormField.linearScaleDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Linear Scale"
            |> FormField.setOrder order
            |> FormField.setLeftLabel "Very Easy"
            |> FormField.setRightLabel "Very Difficult"
            |> FormField.linearScale
        )
    , \order ->
        ( "linearScaleLarge"
        , FormField.linearScaleDefault
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "Linear Scale (large)"
            |> FormField.setOrder order
            |> FormField.setMinScale 0
            |> FormField.setMaxScale 10
            |> FormField.setLeftLabel "Very Easy"
            |> FormField.setRightLabel "Very Difficult"
            |> FormField.linearScale
        )
    , \order ->
        ( "linearScaleNoLabels"
        , FormField.linearScaleDefault
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setEnabledBy "linearScaleLarge"
            |> FormField.setLabel "Linear Scale (No labels)"
            |> FormField.setOrder order
            |> FormField.linearScale
        )
    , \order ->
        ( "dateOfBirth"
        , FormField.dateDefault
            |> FormField.setDateOfBirth
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "Date of Birth"
            |> FormField.setHelperText "You must be between 18 and 65 to apply"
            |> FormField.setMinAge 18
            |> FormField.setMaxAge 65
            |> FormField.setInvalidMessage "You must be between 18 and 65 to apply"
            |> FormField.setOrder order
            |> FormField.date
        )
    , \order ->
        ( "datePast"
        , FormField.dateDefault
            |> FormField.setDatePast
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "Date Started"
            |> FormField.setHelperText "Cannot start before 2000"
            |> FormField.setMinDate (Time.millisToPosix 946684800000)
            |> FormField.setInvalidMessage "Cannot be lodged as started before 2000"
            |> FormField.setOrder order
            |> FormField.date
        )
    , \order ->
        ( "dateFuture"
        , FormField.dateDefault
            |> FormField.setDateFuture
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "Start Date"
            |> FormField.setOrder order
            |> FormField.date
        )
    , \order ->
        ( "date"
        , FormField.dateDefault
            |> FormField.setDateDefault
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "Event Date"
            |> FormField.setOrder order
            |> FormField.date
        )
    , \order ->
        ( "shortField"
        , FormField.textDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setWidth Width.HalfSize
            |> FormField.setLabel "Short Label"
            |> FormField.setOrder order
            |> FormField.setRegexValidation
                [ { pattern = Regex.fromString "\\b[A-Z][a-z]* [A-Z][a-z]*( [A-Z])?\\b" |> Maybe.withDefault Regex.never
                  , message = "Please enter your full name"
                  }
                ]
            |> FormField.text
        )
    , \order ->
        ( "longField"
        , FormField.textDefault
            |> FormField.setIsRequired IsRequired.No
            |> FormField.setWidth Width.HalfSize
            |> FormField.setLabel "This is a very long field label that will wrap over two lines"
            |> FormField.setOrder order
            |> FormField.setRegexValidation
                [ { pattern = Regex.fromString "[A-Za-z\\s]+" |> Maybe.withDefault Regex.never
                  , message = "This is a very long multiline error message that says that only letters and spaces are allowed in this field"
                  }
                ]
            |> FormField.text
        )
    , \order ->
        ( "something"
        , FormField.selectDefault
            |> FormField.setLabel "Something"
            |> FormField.setWidth Width.HalfSize
            |> FormField.setOrder order
            |> FormField.setDisabled
            |> FormField.setSelectablePlaceholder
            |> FormField.select
                [ { label = Nothing, value = "One" }
                , { label = Nothing, value = "Two" }
                ]
        )
    , \order ->
        ( "hidesField"
        , FormField.selectDefault
            |> FormField.setIsRequired IsRequired.No
            |> FormField.setLabel "Hides a field"
            |> FormField.setWidth Width.HalfSize
            |> FormField.setOrder order
            |> FormField.setSelectablePlaceholder
            |> FormField.select
                [ { label = Nothing, value = "One" }
                , { label = Nothing, value = "Two" }
                ]
        )
    , \order ->
        ( "httpSearchableSelectField"
        , FormField.httpSearchableSelectDefault
            |> FormField.setIsRequired IsRequired.No
            |> FormField.setLabel "HTTP Searchable State"
            |> FormField.setWidth Width.HalfSize
            |> FormField.setOrder order
            |> FormField.setOptions
                (RemoteData.Success
                    [ { label = Just "Australian Capital Territory", value = "1" }
                    , { label = Just "New South Wales", value = "2" }
                    , { label = Just "Northern Territory", value = "3" }
                    , { label = Just "Queensland", value = "4" }
                    , { label = Just "South Australian", value = "5" }
                    , { label = Just "Tasmania", value = "6" }
                    , { label = Just "Victorian", value = "7" }
                    , { label = Just "Western Australia", value = "8" }
                    ]
                )
            |> FormField.setUnhiddenBy "hidesField"
            |> FormField.httpSearchableSelect "url"
        )
    , \order ->
        ( "state"
        , let
            options =
                [ { label = Nothing, value = "Australian Capital Territory" }
                , { label = Nothing, value = "New South Wales" }
                , { label = Nothing, value = "Northern Territory" }
                , { label = Nothing, value = "Queensland" }
                , { label = Nothing, value = "South Australian" }
                , { label = Nothing, value = "Tasmania" }
                , { label = Nothing, value = "Victorian" }
                , { label = Nothing, value = "Western Australia" }
                ]
          in
          FormField.selectDefault
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "State"
            |> FormField.setOrder order
            |> FormField.setPlaceholder "State"
            |> FormField.select options
        )
    , \order ->
        ( "modes"
        , let
            options =
                [ { label = Nothing, value = "Car" }
                , { label = Nothing, value = "Tram" }
                , { label = Nothing, value = "Bus" }
                , { label = Nothing, value = "Train" }
                , { label = Nothing, value = "Cycle" }
                ]
          in
          FormField.multiSelectDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "What modes of transport do you use?"
            |> FormField.setOrder order
            |> FormField.setPlaceholder "Mode"
            |> FormField.multiSelect options
        )
    , \order ->
        ( "searchableState"
        , FormField.searchableSelectDefault
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "Searchable State"
            |> FormField.setOrder order
            |> FormField.setOptions
                [ { label = Nothing, value = "Australian Capital Territory" }
                , { label = Nothing, value = "New South Wales" }
                , { label = Nothing, value = "Northern Territory" }
                , { label = Nothing, value = "Queensland" }
                , { label = Nothing, value = "South Australian" }
                , { label = Nothing, value = "Tasmania" }
                , { label = Nothing, value = "Victorian" }
                , { label = Nothing, value = "Western Australia" }
                ]
            |> FormField.setPlaceholder "Searchable State"
            |> FormField.searchableSelect
        )
    , \order ->
        ( "searchableStateWithLabels"
        , FormField.searchableSelectDefault
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "Searchable State"
            |> FormField.setOrder order
            |> FormField.setOptions
                [ { label = Just "Australian Capital Territory", value = "1" }
                , { label = Just "New South Wales", value = "2" }
                , { label = Just "Northern Territory", value = "3" }
                , { label = Just "Queensland", value = "4" }
                , { label = Just "South Australian", value = "5" }
                , { label = Just "Tasmania", value = "6" }
                , { label = Just "Victorian", value = "7" }
                , { label = Just "Western Australia", value = "8" }
                ]
            |> FormField.setPlaceholder "Searchable State With Labels"
            |> FormField.searchableSelect
        )
    , \order ->
        ( "workdays"
        , FormField.searchableMultiSelectDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "What days of the week do you work?"
            |> FormField.setOrder order
            |> FormField.setOptions
                [ { label = Just "Saturday", value = "Sat" }
                , { label = Just "Sunday", value = "Sun" }
                ]
            |> FormField.setSearchableOptions
                [ { label = Just "Monday", value = "Mon" }
                , { label = Just "Tuesday", value = "Tue" }
                , { label = Just "Wednesday", value = "Wed" }
                , { label = Just "Thursday", value = "Thu" }
                , { label = Just "Friday", value = "Fri" }
                ]
            |> FormField.setPlaceholder "Workdays"
            |> FormField.searchableMultiSelect
        )
    , \order ->
        ( "updates"
        , let
            options =
                [ { label = Nothing, value = "Yes" }
                , { label = Nothing, value = "No" }
                , { label = Nothing, value = "Unsure" }
                ]
          in
          FormField.radioDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Are you up to date with your updates?"
            |> FormField.setOrder order
            |> FormField.setDirection Direction.Row
            |> FormField.radio options
        )
    , \order ->
        ( "newsletter"
        , FormField.radioBoolDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Would you like to sign up to our newsletter?"
            |> FormField.setOrder order
            |> FormField.radioBool
        )
    , \order ->
        ( "travel"
        , FormField.radioBoolDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Do you use any of the following modes of transport: "
            |> FormField.setLabelExtraContent { content = markdownLabelExtraContent, classes = Nothing }
            |> FormField.setOrder order
            |> FormField.radioBool
        )
    , \order ->
        ( "newsletterPromotions"
        , FormField.radioBoolDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Would you like to receive promotional offers?"
            |> FormField.setOrder order
            |> FormField.setEnabledBy "newsletter"
            |> FormField.radioBool
        )
    , \order ->
        ( "newsletterFreq"
        , FormField.radioBoolDefault
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setLabel "How often would you like to receive promotional offers?"
            |> FormField.setOrder order
            |> FormField.setUnhiddenBy "newsletterPromotions"
            |> FormField.radioBool
        )
    , \order ->
        ( "NewsletterTags"
        , FormField.tagDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Newsletter Tags"
            |> FormField.setOrder order
            |> FormField.setPlaceholder (Just "Add new tag...")
            |> FormField.setValue (Set.fromList [ "Hello", "Goodbye", "Beta" ])
            |> FormField.tag
        )
    , \order ->
        ( "Checkbox"
        , FormField.checkboxDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "By checking this box, I confirm that we have the above person's consent for the above personal information to be shared and to be contacted for the purposes of a Program, and to be processed."
            |> FormField.setOrder order
            |> FormField.checkbox
        )
    , \order ->
        ( "Checkbox group"
        , FormField.checkboxGroupDefault
            |> (\group ->
                    { group
                        | checkboxes =
                            [ { key = "terms", label = "I accept the [terms and conditions](https://example.com/terms)", required = IsRequired.Yes, tipe = Just GroupCheckboxType.DataCollection, value = False }
                            , { key = "privacy", label = "I have read the **privacy policy**", required = IsRequired.Yes, tipe = Just GroupCheckboxType.PrivacyPolicy, value = False }
                            , { key = "newsletter", label = "Send me the newsletter", required = IsRequired.No, tipe = Nothing, value = False }
                            ]
                    }
               )
            |> FormField.setOrder order
            |> FormField.checkboxGroup
        )
    , \order ->
        ( "Checkbox with link"
        , FormField.checkboxDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "By checking this box, I confirm that we have the above person's consent for the above personal information to be shared and to be contacted for the purposes of a Program, and to be processed in accordance with [Link](google.com)."
            |> FormField.setOrder order
            |> FormField.checkbox
        )
    , \order ->
        ( "httpSelectWithNullableOption"
        , FormField.httpSelectDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "HTTP Select with Nullable Option"
            |> FormField.setOrder order
            |> FormField.setOptions
                (RemoteData.Success
                    [ { label = Just "Australian Capital Territory", value = "1" }
                    , { label = Just "New South Wales", value = "2" }
                    , { label = Just "Northern Territory", value = "3" }
                    , { label = Just "Queensland", value = "4" }
                    , { label = Just "South Australian", value = "5" }
                    , { label = Just "Tasmania", value = "6" }
                    , { label = Just "Victorian", value = "7" }
                    , { label = Just "Western Australia", value = "8" }
                    ]
                )
            |> FormField.setNullableOptionLabel "Other"
            |> FormField.setLabelExtraContent { content = "Instructions for the input below", classes = Just "is-size-7" }
            |> FormField.httpSelect ""
        )
    , \order ->
        ( "unhiddenByHttpSelect"
        , FormField.httpSelectDefault
            |> FormField.setIsRequired IsRequired.Nullable
            |> FormField.setUnhiddenBy "httpSelectWithNullableOption"
            |> FormField.setLabel "Unhidden by HTTP Select with Nullable Option"
            |> FormField.setOrder order
            |> FormField.setOptions
                (RemoteData.Success
                    [ { label = Just "One", value = "1" }
                    , { label = Just "Two", value = "2" }
                    ]
                )
            |> FormField.httpSelect ""
        )
    , \order ->
        ( "nullableOptionText"
        , FormField.textAreaDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Text with a nullable option"
            |> FormField.setOrder order
            |> FormField.setNullableOptionLabel "None of these apply"
            |> FormField.setPlaceholder "Type your answer here"
            |> FormField.text
        )
    , \order ->
        ( "radioCardGroup"
        , let
            options : List RadioCardOption.RadioCardOption
            options =
                [ { value = "labelAndDescription"
                  , label = "Label and description"
                  , labelImg = Nothing
                  , description = Just "Description shown under the label"
                  , backgroundImage = Nothing
                  , selectedBackgroundImage = Nothing
                  , variants = []
                  }
                , { value = "labelOnly"
                  , label = "Label only"
                  , labelImg = Nothing
                  , description = Nothing
                  , backgroundImage = Nothing
                  , selectedBackgroundImage = Nothing
                  , variants = []
                  }
                , { value = "selectedBackground"
                  , label = "Label image, background and selected background"
                  , labelImg = Just "https://placehold.co/160x48/honeydew/blue?text=Label+image"
                  , description = Just "The selected background image replaces the background image"
                  , backgroundImage = Just "https://placehold.co/600x200/honeydew/honeydew"
                  , selectedBackgroundImage = Just "https://placehold.co/600x200/lightgreen/lightgreen"
                  , variants = []
                  }
                , { value = "overlay"
                  , label = "Label image and background (selected colour overlay)"
                  , labelImg = Just "https://placehold.co/160x48/plum/blue?text=Label+image"
                  , description = Just "No selected background image, so the selected colour is overlaid on the background image"
                  , backgroundImage = Just "https://placehold.co/600x200/plum/plum"
                  , selectedBackgroundImage = Nothing
                  , variants = []
                  }
                ]
          in
          FormField.radioCardDefault
            |> FormField.setIsRequired IsRequired.Yes
            |> FormField.setLabel "Radio card"
            |> FormField.setOrder order
            |> FormField.radioCard options
        )
    , \order ->
        ( "conditionalRadioCard"
        , FormField.radioCardDefault
            |> FormField.setIsRequired IsRequired.No
            |> FormField.setLabel "Radio card with variants (content change when 'Label only' is selected above)"
            |> FormField.setOrder order
            |> FormField.radioCard
                [ { value = "a"
                  , label = "Option A"
                  , labelImg = Nothing
                  , description = Just "Description A"
                  , backgroundImage =Nothing
                  , selectedBackgroundImage = Nothing
                  , variants =
                        [ { when =  Condition.Equals "radioCardGroup" "labelOnly"
                          , label = Just "Option A (variant)"
                          , labelImg = Nothing
                          , description = Just "Description A (variant)"
                          , backgroundImage = Nothing
                          , selectedBackgroundImage = Nothing
                          }
                        ]
                  }
                , { value = "b"
                  , label = "Option B"
                  , labelImg = Nothing
                  , description = Just "Description B"
                  , backgroundImage = Nothing
                  , selectedBackgroundImage = Nothing
                  , variants = []
                  }
                ]
        )
    , \order ->
        ( "optionalTextArea"
        , FormField.textAreaDefault
            |> FormField.setIsRequired IsRequired.No
            |> FormField.setLabel "Optional Text Area"
            |> FormField.setOrder order
            |> FormField.setPlaceholder "Type your answer here"
            |> FormField.text
        )
    ]
        |> List.indexedMap (\index field -> field index)
        |> Dict.fromList
