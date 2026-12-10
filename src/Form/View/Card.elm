module Form.View.Card exposing (card)

{-| A selectable card with a title and optional description.
Shared by fields that offer a card-style option, e.g. the nullable ("None of these apply") option.


# Card

@docs card

-}

import Form.Msg as Msg
import Html
import Html.Attributes as HtmlAttributes
import Html.Attributes.Extra as HtmlAttributesExtra
import Html.Events as HtmlEvents
import Html.Extra as HtmlExtra


{-| -}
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
card { id, name, title, description, selected, disabled, onClick } =
    Html.div [ HtmlAttributes.class "radio mt-4" ]
        [ Html.label
            [ HtmlAttributes.for id
            , HtmlAttributes.class "card radio-card p-4"
            , HtmlAttributes.classList [ ( "is-selected", selected ) ]
            ]
            [ Html.input
                [ HtmlAttributes.class "mr-2"
                , HtmlAttributes.type_ "radio"
                , HtmlAttributes.disabled disabled
                , HtmlAttributes.id id
                , HtmlAttributes.name name
                , HtmlAttributes.attribute "aria-checked"
                    (if selected then
                        "true"

                     else
                        "false"
                    )
                , HtmlEvents.onClick onClick
                , HtmlAttributesExtra.attributeIf selected (HtmlAttributes.checked True)
                ]
                []
            , Html.span [ HtmlAttributes.class "radio-card-title has-text-weight-semibold" ] [ Html.text title ]
            , description
                |> Maybe.map (\d -> Html.p [ HtmlAttributes.class "radio-card-description" ] [ Html.text d ])
                |> Maybe.withDefault HtmlExtra.nothing
            ]
        ]
