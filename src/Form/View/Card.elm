module Form.View.Card exposing (card, imageCard)

{-| Selectable cards, used as radio options.

`card` is a title with an optional description.
`imageCard` adds an optional label image, background image and selected background image.


# Card

@docs card, imageCard

-}

import Form.Msg as Msg
import Html
import Html.Attributes as HtmlAttributes
import Html.Events as HtmlEvents
import Html.Extra as HtmlExtra


{-| A card with a title and an optional description.
Shared by fields that offer a card-style option, e.g. the nullable ("None of these apply") option.
-}
card :
    { id : String
    , name : String
    , title : String
    , description : Maybe String
    , selected : Bool
    , disabled : Bool
    , onClick : Msg.Msg
    }
    -> Html.Html Msg.Msg
card config =
    cardLabel config
        [ radioInput config
        , content [ titleText config.title, viewDescription config.description ]
        ]


{-| A card with an optional label image (shown instead of the title, which becomes its alt text),
description, background image and selected background image.
-}
imageCard :
    { id : String
    , name : String
    , title : String
    , labelImg : Maybe String
    , description : Maybe String
    , backgroundImage : Maybe String
    , selectedBackgroundImage : Maybe String
    , selected : Bool
    , disabled : Bool
    , onClick : Msg.Msg
    }
    -> Html.Html Msg.Msg
imageCard config =
    cardLabel config
        [ viewBackground config.selected config.backgroundImage config.selectedBackgroundImage
        , radioInput config
        , content [ viewLabel config.title config.labelImg, viewDescription config.description ]
        ]


cardLabel : { a | id : String, selected : Bool, disabled : Bool } -> List (Html.Html Msg.Msg) -> Html.Html Msg.Msg
cardLabel { id, selected, disabled } =
    Html.label
        [ HtmlAttributes.for id
        , HtmlAttributes.class "card radio-card is-flex is-align-items-center p-4"
        , HtmlAttributes.classList
            [ ( "is-selected", selected )
            , ( "is-disabled", disabled )
            , ( "is-clickable", not disabled )
            ]
        ]


radioInput : { a | id : String, name : String, selected : Bool, disabled : Bool, onClick : Msg.Msg } -> Html.Html Msg.Msg
radioInput { id, name, selected, disabled, onClick } =
    Html.input
        [ HtmlAttributes.class "radio-card-input is-flex-shrink-0 mr-4"
        , HtmlAttributes.type_ "radio"
        , HtmlAttributes.disabled disabled
        , HtmlAttributes.id id
        , HtmlAttributes.name name
        , HtmlEvents.onClick onClick
        , HtmlAttributes.checked selected
        ]
        []


content : List (Html.Html Msg.Msg) -> Html.Html Msg.Msg
content =
    Html.span [ HtmlAttributes.class "radio-card-content is-block is-flex-grow-1" ]


titleText : String -> Html.Html Msg.Msg
titleText title =
    Html.span [ HtmlAttributes.class "has-text-weight-semibold" ] [ Html.text title ]


viewLabel : String -> Maybe String -> Html.Html Msg.Msg
viewLabel title labelImg =
    case labelImg of
        Just url ->
            Html.img [ HtmlAttributes.class "mb-2", HtmlAttributes.src url, HtmlAttributes.alt title ] []

        Nothing ->
            titleText title


viewDescription : Maybe String -> Html.Html Msg.Msg
viewDescription =
    Maybe.map (\description -> Html.p [] [ Html.text description ])
        >> Maybe.withDefault HtmlExtra.nothing


viewBackground : Bool -> Maybe String -> Maybe String -> Html.Html Msg.Msg
viewBackground selected backgroundImage selectedBackgroundImage =
    background selected backgroundImage selectedBackgroundImage
        |> Maybe.map
            (\( imageUrl, hasOverlay ) ->
                Html.span
                    [ HtmlAttributes.class "radio-card-background"
                    , HtmlAttributes.classList [ ( "has-overlay", hasOverlay ) ]
                    , HtmlAttributes.style "background-image" ("url(\"" ++ imageUrl ++ "\")")
                    , HtmlAttributes.attribute "aria-hidden" "true"
                    ]
                    []
            )
        |> Maybe.withDefault HtmlExtra.nothing


{-| The background image to show, and whether the selected colour is overlaid on it.
A selected card uses its selected image when it has one, otherwise the normal image under the overlay.
-}
background : Bool -> Maybe String -> Maybe String -> Maybe ( String, Bool )
background selected maybeBackgroundImage maybeSelectedBackgroundImage =
    case ( selected, maybeBackgroundImage, maybeSelectedBackgroundImage ) of
        ( True, _, Just selectedBackgroundImage ) ->
            Just ( selectedBackgroundImage, False )

        ( True, Just backgroundImage, Nothing ) ->
            Just ( backgroundImage, True )

        ( False, Just backgroundImage, _ ) ->
            Just ( backgroundImage, False )

        _ ->
            Nothing
