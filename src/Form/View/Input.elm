module Form.View.Input exposing (view)

{-| View Input.


# Input

@docs view

-}

import Accessibility.Aria as Aria
import Form.Field as Field
import Form.Field.FieldType as FieldType
import Form.Field.LabelExtraContent as LabelExtraContent
import Form.Field.Required as Required
import Form.Field.Width as Width
import Form.Fields as Fields
import Form.Format.Markdown as Markdown
import Form.Lib.Events as LibEvents
import Form.Lib.String as LibString
import Form.Locale as Locale
import Form.Locale.CountryCode as CountryCode
import Form.Locale.Phone as Phone
import Form.Msg as Msg
import Form.Placeholder.Placeholder as Placeholder
import Form.Validate as Validate
import Form.View.Card as Card
import Form.View.MultiSelect as MultiSelect
import Form.View.Radio as Radio
import Form.View.Select as Select
import Html
import Html.Attributes as HtmlAttributes
import Html.Attributes.Extra as HtmlAttributesExtra
import Html.Events as HtmlEvents
import Html.Extra as HtmlExtra
import Set
import Time


{-| -}
view : Time.Posix -> Bool -> Locale.Locale -> Fields.Fields -> String -> Field.Field -> Html.Html Msg.Msg
view time submitted locale fields key field =
    let
        disabled =
            not (Fields.isEnabled fields field)

        shown =
            Fields.isShown fields field

        maybeLabelExtraContent =
            Field.getLabelExtraContent field

        errorMessage : Maybe String
        errorMessage =
            if submitted then
                validationError time locale fields field

            else
                Nothing

        hasError : Bool
        hasError =
            errorMessage /= Nothing
    in
    HtmlExtra.viewIf shown <|
        Html.div
            [ HtmlAttributes.class "form-input control"
            , HtmlAttributes.classList [ ( "is-disabled", disabled ), ( "has-error", hasError ), ( "is-medium-gap", hasMediumGap field ) ]
            , HtmlAttributesExtra.attributeIf hasError (HtmlAttributes.attribute "data-invalid" "true")
            , HtmlAttributes.class (Width.toStyle (Field.getProperties field).width)
            ]
            [ label key field disabled
            , HtmlExtra.viewMaybe labelExtraContent maybeLabelExtraContent
            , requiredLabel disabled field
            , control time
                locale
                disabled
                hasError
                fields
                key
                field
            , nullableOption disabled key field
            , helpText errorMessage (Field.getHelperText field)
            ]


{-| The nullable ("None of these apply") option shown beneath a field's input.
Selecting it stores `Field.nullableOptionValue`; typing in the input replaces it.
-}
nullableOption : Bool -> String -> Field.Field -> Html.Html Msg.Msg
nullableOption disabled key field =
    case field of
        Field.StringField_ (Field.SimpleField { nullableOptionLabel, value }) ->
            nullableOptionLabel
                |> Maybe.map
                    (\title ->
                        Html.div []
                            [ Card.card
                                { id = key ++ "_nullable"
                                , name = key ++ "_nullable"
                                , title = title
                                , description = Nothing
                                , selected = value == Field.nullableOptionValue
                                , disabled = disabled
                                , onClick = Msg.UpdateStringField key Field.nullableOptionValue
                                }
                            ]
                    )
                |> Maybe.withDefault HtmlExtra.nothing

        _ ->
            HtmlExtra.nothing


{-| The configured placeholder, falling back to the built-in one for the field type.
No attribute is added when both are empty.
-}
placeholderFor : String -> FieldType.FieldType -> Maybe CountryCode.CountryCode -> Html.Attribute Msg.Msg
placeholderFor configured fieldType code =
    let
        placeholder =
            if String.isEmpty configured then
                Placeholder.toPlaceholder fieldType code

            else
                configured
    in
    HtmlAttributesExtra.attributeIf (not (String.isEmpty placeholder)) (HtmlAttributes.placeholder placeholder)


displayValue : String -> String
displayValue value =
    if value == Field.nullableOptionValue then
        ""

    else
        value


label : String -> Field.Field -> Bool -> Html.Html Msg.Msg
label key field disabled =
    HtmlExtra.viewIf (not (Field.isCheckbox field || Field.isCheckboxGroup field)) <|
        (if Field.isSpanLabel field then
            Html.span
                [ HtmlAttributes.class "label"
                , HtmlAttributes.id key
                ]

         else
            Html.label
                [ HtmlAttributes.class "label"
                , HtmlAttributes.for key
                ]
        )
            [ Html.text (Field.getLabel field)
            , HtmlExtra.viewIf (not (isTextArea field) && not disabled) <|
                if isRequired field then
                    Html.span [ HtmlAttributes.class "has-text-danger" ] [ Html.text " *" ]

                else
                    Html.text " (optional)"
            ]


isRequired : Field.Field -> Bool
isRequired field =
    Field.isRequired field == Required.Yes


{-| Fields made of separate blocks (selectable options, or a "none of these apply" option) space
every child at the medium gap instead of the small one. See `is-medium-gap` in form.css.
-}
hasMediumGap : Field.Field -> Bool
hasMediumGap field =
    case field of
        Field.StringField_ (Field.RadioField _) ->
            True

        Field.StringField_ (Field.RadioCardField _) ->
            True

        Field.StringField_ (Field.SimpleField { nullableOptionLabel }) ->
            nullableOptionLabel /= Nothing

        Field.BoolField_ (Field.RadioBoolField _) ->
            True

        Field.BoolField_ (Field.RadioEnumField _) ->
            True

        Field.GroupField_ (Field.CheckboxGroupField _) ->
            True

        _ ->
            False


isTextArea : Field.Field -> Bool
isTextArea field =
    case field of
        Field.StringField_ (Field.SimpleField { tipe }) ->
            tipe == FieldType.TextArea

        _ ->
            False


{-| Text areas show "Required" / "Optional" on its own line above the input rather than inline in the label.
-}
requiredLabel : Bool -> Field.Field -> Html.Html Msg.Msg
requiredLabel disabled field =
    HtmlExtra.viewIf (isTextArea field && not disabled) <|
        Html.p [ HtmlAttributes.class "help" ]
            (if isRequired field then
                [ Html.span [ HtmlAttributes.class "has-text-danger" ] [ Html.text "*" ]
                , Html.text "Required"
                ]

             else
                [ Html.text "Optional" ]
            )


labelExtraContent : LabelExtraContent.LabelExtraContent -> Html.Html Msg.Msg
labelExtraContent { content, classes } =
    Html.div
        [ HtmlAttributes.class <| "form-label-extra " ++ Maybe.withDefault "" classes
        ]
        (Markdown.toHtml content)


control : Time.Posix -> Locale.Locale -> Bool -> Bool -> Fields.Fields -> String -> Field.Field -> Html.Html Msg.Msg
control time (Locale.Locale _ code) disabled hasError fields key field =
    case field of
        Field.StringField_ (Field.SimpleField properties) ->
            case properties.tipe of
                FieldType.Phone ->
                    phone time code disabled hasError key field

                FieldType.TextArea ->
                    textarea key properties disabled hasError

                _ ->
                    input time (Just code) disabled hasError key field

        Field.StringField_ (Field.ColorField properties) ->
            color key properties disabled hasError

        Field.StringField_ (Field.DateField _) ->
            input time (Just code) disabled hasError key field

        Field.StringField_ (Field.SelectField properties) ->
            Select.select key properties disabled hasError

        Field.StringField_ (Field.SearchableSelectField properties) ->
            Select.searchableSelect key properties disabled

        Field.StringField_ (Field.HttpSelectField properties) ->
            Select.httpSelect key properties disabled hasError

        Field.StringField_ (Field.HttpSearchableSelectField properties) ->
            Select.httpSearchableSelect key properties disabled

        Field.StringField_ (Field.RadioField properties) ->
            Radio.radio key properties disabled

        Field.StringField_ ((Field.RadioCardField _) as stringField) ->
            case Fields.resolveStringFieldOptions fields stringField of
                Field.RadioCardField properties ->
                    Radio.radioCard key properties disabled

                _ ->
                    HtmlExtra.nothing

        Field.MultiStringField_ (Field.MultiSelectField properties) ->
            MultiSelect.multiSelect key properties disabled

        Field.MultiStringField_ (Field.SearchableMultiSelectField properties) ->
            MultiSelect.searchableMultiSelect key properties disabled

        Field.MultiStringField_ (Field.MultiHttpSelectField properties) ->
            MultiSelect.multiHttpSelect key properties disabled

        Field.MultiStringField_ (Field.TagField _) ->
            input time Nothing disabled hasError key field

        Field.BoolField_ (Field.CheckboxField properties) ->
            checkbox (Msg.UpdateBoolField key) properties disabled

        Field.GroupField_ (Field.CheckboxGroupField properties) ->
            checkboxGroup key properties disabled

        Field.BoolField_ (Field.RadioBoolField properties) ->
            Radio.radioBool key properties disabled

        Field.BoolField_ (Field.RadioEnumField properties) ->
            Radio.radioEnum key properties disabled

        Field.IntegerField_ (Field.SimpleIntegerField _) ->
            input time Nothing disabled hasError key field

        Field.IntegerField_ (Field.LinearScaleField _) ->
            input time Nothing disabled hasError key field


input : Time.Posix -> Maybe CountryCode.CountryCode -> Bool -> Bool -> String -> Field.Field -> Html.Html Msg.Msg
input time code disabled hasError key field =
    let
        renderInput configuredPlaceholder fieldType properties =
            Html.input
                [ HtmlAttributes.id key
                , HtmlAttributes.name key
                , HtmlAttributes.disabled disabled
                , HtmlAttributes.class (FieldType.toClass fieldType)
                , HtmlAttributes.classList [ ( "is-danger", hasError ) ]
                , HtmlAttributes.type_ (FieldType.toType fieldType)
                , HtmlAttributes.value (displayValue properties.value)
                , HtmlAttributes.required (properties.required == Required.Yes)
                , placeholderFor configuredPlaceholder fieldType code
                , HtmlEvents.onInput <| Msg.UpdateStringField key
                , HtmlAttributesExtra.attributeMaybe (HtmlAttributes.attribute "autocomplete") (FieldType.toAutoComplete fieldType)
                , HtmlAttributesExtra.attributeMaybe HtmlAttributes.min (Field.getMin time field)
                , HtmlAttributesExtra.attributeMaybe HtmlAttributes.max (Field.getMax time field)
                , HtmlAttributesExtra.attributeMaybe HtmlAttributes.maxlength (FieldType.toMaxLength fieldType)
                ]
                []
    in
    case field of
        Field.StringField_ (Field.SimpleField properties) ->
            let
                fieldType =
                    FieldType.StringType (FieldType.SimpleType properties.tipe)
            in
            renderInput properties.placeholder fieldType properties

        Field.StringField_ (Field.DateField properties) ->
            let
                fieldType =
                    FieldType.StringType (FieldType.DateType properties.tipe)
            in
            renderInput "" fieldType properties

        Field.IntegerField_ (Field.SimpleIntegerField properties) ->
            Html.input
                [ HtmlAttributes.id key
                , HtmlAttributes.name key
                , HtmlAttributes.disabled disabled
                , HtmlAttributes.class "input"
                , HtmlAttributes.classList [ ( "is-danger", hasError ) ]
                , HtmlAttributes.type_ "number"
                , HtmlAttributes.pattern "\\d*"
                , HtmlAttributes.style "width" "6em"
                , HtmlAttributes.value (LibString.fromMaybeInt properties.value)
                , HtmlAttributes.required (properties.required == Required.Yes)
                , HtmlEvents.onInput <| Msg.UpdateIntegerField key
                , HtmlAttributesExtra.attributeMaybe HtmlAttributes.min
                    (Field.getMin time field)
                , HtmlAttributesExtra.attributeMaybe HtmlAttributes.max
                    (Field.getMax time field)
                ]
                []

        Field.IntegerField_ (Field.LinearScaleField properties) ->
            linearScale key properties disabled

        Field.MultiStringField_ (Field.TagField properties) ->
            tag key properties disabled hasError

        _ ->
            HtmlExtra.nothing


textarea : String -> Field.SimpleFieldProperties -> Bool -> Bool -> Html.Html Msg.Msg
textarea key field disabled hasError =
    Html.textarea
        [ HtmlAttributes.id key
        , HtmlAttributes.name key
        , HtmlAttributes.disabled disabled
        , HtmlAttributes.class "textarea"
        , HtmlAttributes.classList [ ( "is-danger", hasError ) ]
        , HtmlAttributes.value (displayValue field.value)
        , HtmlAttributes.required (field.required == Required.Yes)
        , placeholderFor field.placeholder (FieldType.StringType (FieldType.SimpleType field.tipe)) Nothing
        , HtmlEvents.onInput <| Msg.UpdateStringField key
        ]
        []


color : String -> Field.ColorFieldProperties -> Bool -> Bool -> Html.Html Msg.Msg
color key field disabled hasError =
    Html.div [ HtmlAttributes.class "is-flex is-align-items-center" ]
        [ Html.input
            [ HtmlAttributes.id key
            , HtmlAttributes.name key
            , HtmlAttributes.disabled disabled
            , HtmlAttributes.class "input"
            , HtmlAttributes.classList [ ( "is-danger", hasError ) ]
            , HtmlAttributes.style "width" "4em"
            , HtmlAttributes.type_ "color"
            , HtmlAttributes.value field.value
            , HtmlAttributes.required (field.required == Required.Yes)
            , HtmlEvents.onInput <| Msg.UpdateStringField key
            ]
            []
        , HtmlExtra.viewIf field.showHexValue <|
            Html.span [ HtmlAttributes.class "form-hex-value is-family-monospace" ] [ Html.text field.value ]
        ]


linearScale : String -> Field.LinearScaleFieldProperties -> Bool -> Html.Html Msg.Msg
linearScale key field disabled =
    Html.div [ HtmlAttributes.id key, HtmlAttributes.name key, HtmlAttributes.class "linear-scale is-flex-tablet is-align-items-end is-justify-content-space-between" ]
        (HtmlExtra.viewMaybe (\left -> Html.p [] [ Html.text left ]) field.leftLabel
            :: (List.map
                    (\v ->
                        let
                            id : String
                            id =
                                key ++ "_" ++ String.fromInt v
                        in
                        Html.div [ HtmlAttributes.class "radio is-flex-mobile has-text-centered" ]
                            [ Html.label
                                [ HtmlAttributes.class "is-block is-clickable"
                                , HtmlAttributes.for id
                                ]
                                [ Html.text <| String.fromInt v ]
                            , Html.input
                                [ HtmlAttributes.id id
                                , HtmlAttributes.class "form-radio-input"
                                , HtmlAttributes.type_ "radio"
                                , HtmlAttributes.disabled disabled
                                , HtmlAttributesExtra.attributeIf (field.value == Just v) (HtmlAttributes.checked True)
                                , HtmlEvents.onClick <| Msg.UpdateIntegerField key (String.fromInt v)
                                ]
                                []
                            ]
                    )
                    (List.range field.min field.max)
                    ++ [ HtmlExtra.viewMaybe (\right -> Html.p [] [ Html.text right ]) field.rightLabel ]
               )
        )


tag : String -> Field.TagFieldProperties -> Bool -> Bool -> Html.Html Msg.Msg
tag key field disabled hasError =
    let
        addMsg : Msg.Msg
        addMsg =
            Msg.UpdateTags key field.inputBar True
    in
    Html.div []
        [ Html.div [ HtmlAttributes.class "field has-addons" ]
            [ Html.p [ HtmlAttributes.class "control is-expanded" ]
                [ Html.input
                    [ HtmlAttributes.id key
                    , HtmlAttributes.name key
                    , HtmlAttributes.disabled disabled
                    , HtmlAttributes.class "input"
                    , HtmlAttributes.classList [ ( "is-danger", hasError ) ]
                    , HtmlAttributes.placeholder (Maybe.withDefault "" field.placeholder)
                    , HtmlEvents.onInput (Msg.UpdateTagInput key)
                    , LibEvents.onEnter (Msg.UpdateTags key field.inputBar True)
                    , HtmlAttributes.value field.inputBar
                    ]
                    []
                ]
            , Html.p [ HtmlAttributes.class "control" ]
                [ Html.button
                    [ HtmlAttributes.class "button is-link"
                    , HtmlAttributes.disabled disabled
                    , HtmlEvents.onClick addMsg
                    ]
                    [ Html.text "Add" ]
                ]
            ]
        , viewTags key field.value
        ]


viewTags : String -> Set.Set String -> Html.Html Msg.Msg
viewTags key tags =
    Html.div [ HtmlAttributes.class "form-tags" ]
        (List.map
            (\t ->
                Html.span [ HtmlAttributes.class "tag is-link" ]
                    [ Html.text t
                    , Html.button
                        [ HtmlAttributes.class "delete is-small"
                        , Aria.label <| "Delete " ++ t ++ " Tag"
                        , HtmlEvents.onClick (Msg.UpdateTags key t False)
                        ]
                        []
                    ]
            )
            (Set.toList tags)
        )


phone : Time.Posix -> CountryCode.CountryCode -> Bool -> Bool -> String -> Field.Field -> Html.Html Msg.Msg
phone time code disabled hasError key field =
    Html.div [ HtmlAttributes.class "field has-addons" ]
        [ Html.p [ HtmlAttributes.class "control" ]
            [ Html.span [ HtmlAttributes.class "button is-static" ] [ Html.text (Phone.phonePrefix code) ] ]
        , Html.p [ HtmlAttributes.class "control is-expanded" ]
            [ input time (Just code) disabled hasError key field ]
        ]


checkboxGroup : String -> Field.CheckboxGroupFieldProperties -> Bool -> Html.Html Msg.Msg
checkboxGroup key properties disabled =
    Html.div [ HtmlAttributes.class "checkbox-group form-options" ]
        (List.map
            (\groupCheckbox ->
                checkbox (Msg.UpdateCheckboxGroupField key groupCheckbox.key) groupCheckbox disabled
            )
            properties.checkboxes
        )


checkbox : (Bool -> Msg.Msg) -> { a | label : String, value : Bool } -> Bool -> Html.Html Msg.Msg
checkbox toMsg field disabled =
    let
        toggledValue =
            not field.value
    in
    Html.div [ HtmlAttributes.class "control" ]
        [ Html.label [ HtmlAttributes.class "checkbox is-flex is-align-items-start" ]
            [ Html.input
                [ HtmlAttributes.class "form-checkbox-input"
                , HtmlAttributes.disabled disabled
                , HtmlAttributes.type_ "checkbox"
                , HtmlAttributes.checked field.value
                , HtmlEvents.onClick <| toMsg toggledValue
                ]
                []
            , Html.div [] (Markdown.toHtml field.label)
            ]
        ]


{-| The text under the input: the error when there is one (it replaces the helper text),
otherwise the helper text. Nothing is rendered when there is neither.
-}
helpText : Maybe String -> Maybe String -> Html.Html Msg.Msg
helpText errorMessage helperText =
    case ( errorMessage, helperText ) of
        ( Just message, _ ) ->
            Html.p [ HtmlAttributes.class "help is-danger" ] [ Html.text message ]

        ( Nothing, Just helper ) ->
            Html.p [ HtmlAttributes.class "help" ] [ Html.text helper ]

        ( Nothing, Nothing ) ->
            HtmlExtra.nothing


validationError : Time.Posix -> Locale.Locale -> Fields.Fields -> Field.Field -> Maybe String
validationError now locale fields field =
    case Validate.validateField now locale fields field of
        Err err ->
            Just (Validate.fieldErrorToMessage locale field err)

        Ok _ ->
            Nothing
