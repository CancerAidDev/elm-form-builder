module Form.View.Select exposing (select, searchableSelect, httpSelect, httpSearchableSelect)

{-| View Select Fields


# Select

@docs select, searchableSelect, httpSelect, httpSearchableSelect

-}

import Accessibility.Aria as Aria
import Accessibility.Key as Key
import Form.Field as Field
import Form.Field.Option as Option
import Form.Field.Required as IsRequired
import Form.Msg as Msg
import Form.View.Dropdown as Dropdown
import Html
import Html.Attributes as HtmlAttributes
import Html.Events as HtmlEvents
import Html.Extra as HtmlExtra
import RemoteData
import Set


{-| -}
select : String -> Field.SelectFieldProperties {} -> Bool -> Bool -> Html.Html Msg.Msg
select key { value, required, options, hidden, placeholder, hasSelectablePlaceholder, nullableOptionLabel } disabled hasError =
    HtmlExtra.viewIf (not hidden) <|
        Html.div [ HtmlAttributes.class "select is-fullwidth", HtmlAttributes.classList [ ( "is-danger", hasError ) ] ]
            [ Html.select
                [ HtmlAttributes.id key
                , HtmlAttributes.name key
                , HtmlAttributes.required (required == IsRequired.Yes)
                , HtmlAttributes.disabled disabled
                , HtmlEvents.onInput <| Msg.UpdateStringField key
                ]
                (viewPlaceholder hasSelectablePlaceholder placeholder
                    :: List.map (viewOption value) (options ++ nullableOption nullableOptionLabel)
                )
            ]


nullableOption : Maybe String -> List Option.Option
nullableOption maybeLabel =
    case maybeLabel of
        Just label ->
            [ { value = Field.nullableOptionValue, label = Just label } ]

        Nothing ->
            []


viewPlaceholder : Bool -> String -> Html.Html Msg.Msg
viewPlaceholder selectabled placeholder =
    Html.option
        [ HtmlAttributes.value placeholder
        , HtmlAttributes.disabled (not selectabled)
        , HtmlAttributes.selected (not selectabled)
        , HtmlAttributes.hidden (not selectabled)
        ]
        [ Html.text placeholder ]


viewOption : String -> Option.Option -> Html.Html Msg.Msg
viewOption selectedValue option =
    Html.option
        [ HtmlAttributes.value option.value
        , HtmlAttributes.selected <| option.value == selectedValue
        ]
        [ Html.text (option.label |> Maybe.withDefault option.value) ]


{-| -}
searchableSelect : String -> Field.SearchableSelectFieldProperties -> Bool -> Html.Html Msg.Msg
searchableSelect key properties disabled =
    Html.div [ HtmlAttributes.class "dropdown is-active is-flex is-fullwidth" ]
        [ dropdownTrigger key properties disabled
        , HtmlExtra.viewIf properties.showDropdown <| searchableDropdownMenu key properties
        ]


{-| -}
httpSearchableSelect : String -> Field.HttpSearchableSelectFieldProperties -> Bool -> Html.Html Msg.Msg
httpSearchableSelect key properties disabled =
    RemoteData.map
        (\options ->
            searchableSelect
                key
                { value = properties.value
                , required = properties.required
                , default = properties.default
                , options = options
                , label = properties.label
                , labelExtraContent = properties.labelExtraContent
                , width = properties.width
                , enabledBy = properties.enabledBy
                , order = properties.order
                , disabled = properties.disabled
                , hidden = properties.hidden
                , unhiddenBy = properties.unhiddenBy
                , helperText = properties.helperText
                , requiredMessage = properties.requiredMessage
                , placeholder = properties.placeholder
                , hasSelectablePlaceholder = properties.hasSelectablePlaceholder
                , showDropdown = properties.showDropdown
                , searchInput = properties.searchInput
                , nullableOptionLabel = properties.nullableOptionLabel
                }
                disabled
        )
        properties.options
        |> RemoteData.withDefault HtmlExtra.nothing


dropdownTrigger : String -> Field.SearchableSelectFieldProperties -> Bool -> Html.Html Msg.Msg
dropdownTrigger key ({ placeholder, value, showDropdown, options, required } as field) disabled =
    let
        valueLabel =
            List.filter (\option -> option.value == value) options
                |> List.head
                |> Maybe.andThen (\option -> option.label)
                |> Maybe.withDefault value

        selectPlaceholder =
            if value == "" then
                placeholder

            else
                valueLabel

        selectLabel =
            if value == "" then
                field.label

            else
                valueLabel ++ ", " ++ field.label
    in
    Html.div [ HtmlAttributes.class "dropdown-trigger is-flex", HtmlAttributes.style "width" "100%" ]
        [ Html.button
            [ HtmlAttributes.disabled disabled
            , HtmlAttributes.class "button pl-4 pr-0 is-fullwidth is-justify-content-space-between"
            , HtmlEvents.onClick <| Msg.UpdateShowDropdown key (not showDropdown)
            , Key.onKeyDown [ Key.escape <| Msg.UpdateShowDropdown key False ]
            , Aria.hasMenuPopUp
            , Aria.expanded showDropdown
            , Aria.label selectLabel
            , HtmlAttributes.id key
            ]
            [ Html.span [ HtmlAttributes.id <| key ++ "_value" ] [ Html.text selectPlaceholder ]
            , Dropdown.dropdownIcon showDropdown
            ]
        , HtmlExtra.viewIf (required /= IsRequired.Yes)
            (Html.button
                [ HtmlAttributes.disabled disabled
                , HtmlAttributes.class "ml-2 button"
                , HtmlEvents.onClick <| Msg.ResetField key
                ]
                [ Html.text "Reset" ]
            )
        ]


searchableDropdownMenu : String -> Field.SearchableSelectFieldProperties -> Html.Html Msg.Msg
searchableDropdownMenu key properties =
    let
        filteredOptions =
            Dropdown.filteredOptions properties.searchInput (properties.options ++ nullableOption properties.nullableOptionLabel)
    in
    Html.div []
        [ Dropdown.overlay key
        , Html.div
            [ HtmlAttributes.class "dropdown-menu"
            , HtmlAttributes.id key
            , Aria.roleDescription "menu"
            , Aria.controls [ "dropdown-menu" ]
            , Key.onKeyDown [ Key.escape <| Msg.UpdateShowDropdown key False ]
            ]
            [ Html.div [ HtmlAttributes.class "dropdown-content" ]
                [ Dropdown.searchBar key properties.searchInput (Set.singleton properties.value) filteredOptions
                , Html.hr [ HtmlAttributes.class "dropdown-divider" ] []
                , Html.div [ HtmlAttributes.class "dropdown-items" ] <|
                    List.map (viewSearchableOption key properties) filteredOptions
                ]
            ]
        ]


viewSearchableOption : String -> Field.SelectFieldProperties a -> Option.Option -> Html.Html Msg.Msg
viewSearchableOption key properties option =
    HtmlExtra.viewIf (not properties.hidden) <|
        Html.div
            [ HtmlAttributes.class "dropdown-item mr-2"
            , HtmlEvents.onClick <| Msg.UpdateSearchableSelectField key option.value
            , Key.onKeyDown <| List.map (\k -> k <| Msg.UpdateSearchableSelectField key option.value) [ Key.enter, Key.space ]
            ]
            [ Html.p [ HtmlAttributes.class "is-clickable", HtmlAttributes.attribute "role" "option", HtmlAttributes.tabindex 0 ]
                [ Html.text (option.label |> Maybe.withDefault option.value) ]
            ]


{-| -}
httpSelect : String -> Field.HttpSelectFieldProperties -> Bool -> Bool -> Html.Html Msg.Msg
httpSelect key properties disabled hasError =
    RemoteData.map
        (\options ->
            select
                key
                { value = properties.value
                , required = properties.required
                , default = properties.default
                , options = options
                , label = properties.label
                , labelExtraContent = properties.labelExtraContent
                , width = properties.width
                , enabledBy = properties.enabledBy
                , order = properties.order
                , disabled = properties.disabled
                , hidden = properties.hidden
                , unhiddenBy = properties.unhiddenBy
                , helperText = properties.helperText
                , requiredMessage = properties.requiredMessage
                , placeholder = properties.placeholder
                , hasSelectablePlaceholder = properties.hasSelectablePlaceholder
                , nullableOptionLabel = properties.nullableOptionLabel
                }
                disabled
                hasError
        )
        properties.options
        |> RemoteData.withDefault HtmlExtra.nothing
