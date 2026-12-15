module Form.View.Radio exposing (radio, radioBool, radioCard, radioEnum)

{-| View Radio Fields


# Radio

@docs radio, radioBool, radioCard, radioEnum

-}

import Accessibility.Aria as Aria
import Dict
import Form.Field as Field
import Form.Field.Direction as Direction
import Form.Field.Option as Option
import Form.Field.RadioBool as RadioBool
import Form.Field.RadioCardOption as RadioCardOption
import Form.Field.RadioEnum as RadioEnum
import Form.Fields as Fields
import Form.Msg as Msg
import Form.View.Card as Card
import Html
import Html.Attributes as HtmlAttributes
import Html.Attributes.Extra as HtmlAttributesExtra
import Html.Events as HtmlEvents
import Html.Extra as HtmlExtra


{-| -}
radio : String -> Field.RadioFieldProperties -> Bool -> Html.Html Msg.Msg
radio key properties disabled =
    radioContainer key (List.map (viewRadioOption key properties disabled) properties.options)


viewRadioOption : String -> Field.RadioFieldProperties -> Bool -> Option.Option -> Html.Html Msg.Msg
viewRadioOption key { default, direction, value, disabled, hidden } enabledByDisabled option =
    let
        checked =
            (value == "" && default == Just option.value) || (value == option.value)

        id =
            key ++ "_" ++ option.value
    in
    HtmlExtra.viewIf (not hidden) <|
        optionDiv
            direction
            [ Html.input
                [ HtmlAttributes.class "form-radio-input"
                , HtmlAttributes.type_ "radio"
                , HtmlAttributes.disabled (disabled || enabledByDisabled)
                , HtmlAttributes.id id
                , HtmlAttributes.name key
                , HtmlEvents.onClick <| Msg.UpdateRadioStringField key option
                , HtmlAttributesExtra.attributeIf checked (HtmlAttributes.checked True)
                ]
                []
            , optionLabel id (Maybe.withDefault option.value option.label)
            ]


{-| Radio field where each option is a card.
-}
radioCard : String -> Field.RadioCardFieldProperties -> Bool -> Fields.Fields -> Html.Html Msg.Msg
radioCard key { default, value, disabled, hidden, options } enabledByDisabled fields =
    let
        resolvedOptions : List RadioCardOption.RadioCardOption
        resolvedOptions =
            let
                lookup linkedFieldKey =
                    Dict.get linkedFieldKey fields |> Maybe.andThen Field.getStringValue
            in
            List.map (RadioCardOption.resolve lookup) options
    in
    HtmlExtra.viewIf (not hidden) <|
        radioCardContainer key
            (List.map
                (\option ->
                    Html.div []
                        [ Card.imageCard
                            { id = key ++ "_" ++ option.value
                            , name = key
                            , title = option.label
                            , labelImage = option.labelImage
                            , description = option.description
                            , backgroundImage = option.backgroundImage
                            , selectedBackgroundImage = option.selectedBackgroundImage
                            , selected = (value == "" && default == Just option.value) || (value == option.value)
                            , disabled = disabled || enabledByDisabled
                            , onClick = Msg.UpdateRadioStringField key (RadioCardOption.toOption option)
                            }
                        ]
                )
                resolvedOptions
            )


{-| -}
radioBool : String -> Field.RadioBoolFieldProperties -> Bool -> Html.Html Msg.Msg
radioBool key properties disabled =
    radioContainer key (List.map (viewRadioBoolOption key properties disabled) [ True, False ])


viewRadioBoolOption : String -> Field.RadioBoolFieldProperties -> Bool -> Bool -> Html.Html Msg.Msg
viewRadioBoolOption key { value, disabled, hidden } enabledByDisabled option =
    let
        checked =
            value == Just option

        id =
            key ++ "_" ++ RadioBool.toString option
    in
    HtmlExtra.viewIf (not hidden) <|
        optionDiv
            Direction.Column
            [ Html.input
                [ HtmlAttributes.class "form-radio-input"
                , HtmlAttributes.type_ "radio"
                , HtmlAttributes.disabled (disabled || enabledByDisabled)
                , HtmlAttributes.id id
                , HtmlAttributes.name key
                , HtmlEvents.onClick <| Msg.UpdateRadioBoolField key option
                , HtmlAttributesExtra.attributeIf checked (HtmlAttributes.checked True)
                ]
                []
            , optionLabel id (RadioBool.toString option)
            ]


{-| -}
radioEnum : String -> Field.RadioEnumFieldProperties -> Bool -> Html.Html Msg.Msg
radioEnum key properties disabled =
    radioContainer key (List.map (viewRadioEnumOption key properties disabled) properties.options)


viewRadioEnumOption : String -> Field.RadioEnumFieldProperties -> Bool -> RadioEnum.Value -> Html.Html Msg.Msg
viewRadioEnumOption key { default, value, disabled, hidden } enabledByDisabled option =
    let
        checked =
            (value == Nothing && default == Just option) || (value == Just option)

        id =
            key ++ "_" ++ RadioEnum.toString option
    in
    HtmlExtra.viewIf (not hidden) <|
        optionDiv
            Direction.Column
            [ Html.input
                [ HtmlAttributes.class "form-radio-input"
                , HtmlAttributes.type_ "radio"
                , HtmlAttributes.disabled (disabled || enabledByDisabled)
                , HtmlAttributes.id id
                , HtmlAttributes.name key
                , HtmlEvents.onClick <| Msg.UpdateRadioEnumField key option
                , HtmlAttributesExtra.attributeIf checked (HtmlAttributes.checked True)
                ]
                []
            , optionLabel id (RadioEnum.toString option)
            ]


radioCardContainer : String -> List (Html.Html Msg.Msg) -> Html.Html Msg.Msg
radioCardContainer key =
    Html.div
        [ HtmlAttributes.class "form-options"
        , HtmlAttributes.attribute "role" "radiogroup"
        , Aria.labelledBy key
        ]


radioContainer : String -> List (Html.Html Msg.Msg) -> Html.Html Msg.Msg
radioContainer key =
    Html.div
        [ HtmlAttributes.class "control form-options"
        , HtmlAttributes.attribute "role" "radiogroup"
        , Aria.labelledBy key
        ]


optionDiv : Direction.Direction -> List (Html.Html Msg.Msg) -> Html.Html Msg.Msg
optionDiv direction =
    Html.div
        [ HtmlAttributes.class "radio column"
        , HtmlAttributes.class <|
            case direction of
                Direction.Row ->
                    "is-12"

                Direction.Column ->
                    "is-4"
        ]


optionLabel : String -> String -> Html.Html Msg.Msg
optionLabel id value =
    Html.label
        [ HtmlAttributes.for id
        ]
        [ Html.text value ]
