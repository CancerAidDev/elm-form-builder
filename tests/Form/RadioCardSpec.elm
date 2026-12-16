module Form.RadioCardSpec exposing (suite)

import Dict
import Expect
import Form.Field as Field
import Form.Field.RadioCardOption as RadioCardOption
import Form.Fields as Fields
import Form.Locale as Locale
import Form.Msg as Msg
import Form.Validate as Validate
import Form.View.Card as Card
import Html.Attributes
import Json.Decode as Decode
import Test
import Test.Html.Query as Query
import Test.Html.Selector as Selector
import Time


fieldsJson : String -> String
fieldsJson required =
    """[
      { "type": "radio_card", "required": """ ++ required ++ """, "key": "f", "label": "F", "width": "100%",
        "options": [
          { "value": "a", "label": "A", "description": "Desc A", "backgroundImage": "bg.png" },
          { "value": "b", "label": "B", "labelImage": "b.png" }
        ] }
    ]"""


variantJson : String
variantJson =
    """[
      { "type": "text", "required": false, "key": "other", "label": "Other", "width": "100%" },
      { "type": "radio_card", "required": true, "key": "f", "label": "F", "width": "100%",
        "options": [
          { "value": "a", "label": "A", "description": "Desc A", "backgroundImage": "a.png",
            "variants": [
              { "when": { "field": "other", "equals": "x" }, "label": "A for x", "description": "Desc A for x" },
              { "when": { "field": "other", "equals": "x" }, "label": "ignored" },
              { "when": { "field": "other", "equals": "y" }, "label": "A for y" }
            ] },
          { "value": "b", "label": "B" }
        ] }
    ]"""


variantFields : String -> Fields.Fields
variantFields otherValue =
    decodeFields variantJson
        |> Fields.updateStringField "other" otherValue


{-| The options as shown for the current field values: value, label, description, backgroundImage
-}
shownOptions : Fields.Fields -> List { value : String, label : String, description : Maybe String, backgroundImage : Maybe String }
shownOptions fields =
    case Dict.get "f" fields of
        Just (Field.StringField_ stringField) ->
            case stringField of
                Field.RadioCardField props ->
                    props.options
                        |> List.map (RadioCardOption.resolve (\key -> Dict.get key fields |> Maybe.andThen Field.getStringValue))
                        |> List.map (\o -> { value = o.value, label = o.label, description = o.description, backgroundImage = o.backgroundImage })

                _ ->
                    []

        _ ->
            []


valueOf : Fields.Fields -> Maybe String
valueOf fields =
    Dict.get "f" fields |> Maybe.andThen Field.getStringValue


decodeFields : String -> Fields.Fields
decodeFields json =
    Decode.decodeString (Fields.decoder (Time.millisToPosix 0)) json
        |> Result.withDefault Dict.empty


card :
    { selected : Bool, labelImage : Maybe String, description : Maybe String, backgroundImage : Maybe String, selectedBackgroundImage : Maybe String }
    -> Query.Single Msg.Msg
card { selected, labelImage, description, backgroundImage, selectedBackgroundImage } =
    Card.imageCard
        { id = "f_a"
        , name = "f"
        , title = "A"
        , labelImage = labelImage
        , description = description
        , backgroundImage = backgroundImage
        , selectedBackgroundImage = selectedBackgroundImage
        , selected = selected
        , disabled = False
        , onClick = Msg.UpdateRadioStringField "f" { value = "a", label = Just "A" }
        }
        |> Query.fromHtml


plain : { selected : Bool, labelImage : Maybe String, description : Maybe String, backgroundImage : Maybe String, selectedBackgroundImage : Maybe String }
plain =
    { selected = False, labelImage = Nothing, description = Nothing, backgroundImage = Nothing, selectedBackgroundImage = Nothing }


suite : Test.Test
suite =
    Test.describe "Radio card field"
        [ Test.test "shows the first matching variant, keeping the keys it does not set" <|
            \_ ->
                shownOptions (variantFields "x")
                    |> Expect.equal [ { value = "a", label = "A for x", description = Just "Desc A for x", backgroundImage = Just "a.png" }, { value = "b", label = "B", description = Nothing, backgroundImage = Nothing } ]
        , Test.test "shows a later variant when only it matches" <|
            \_ ->
                shownOptions (variantFields "y")
                    |> Expect.equal [ { value = "a", label = "A for y", description = Just "Desc A", backgroundImage = Just "a.png" }, { value = "b", label = "B", description = Nothing, backgroundImage = Nothing } ]
        , Test.test "shows the option's own content when no variant matches" <|
            \_ ->
                shownOptions (variantFields "z")
                    |> Expect.equal [ { value = "a", label = "A", description = Just "Desc A", backgroundImage = Just "a.png" }, { value = "b", label = "B", description = Nothing, backgroundImage = Nothing } ]
        , Test.test "selection and validation are unchanged when the other field changes" <|
            \_ ->
                let
                    fields =
                        variantFields "x"
                            |> Fields.updateOptionField "f" { value = "a", label = Nothing }
                            |> Fields.updateStringField "other" "y"
                in
                Expect.equal ( Just "a", True ) ( valueOf fields, Validate.isValid (Time.millisToPosix 0) Locale.enAU fields )
        , Test.test "decodes as a radio card field with its options" <|
            \_ ->
                case Dict.get "f" (decodeFields (fieldsJson "true")) of
                    Just (Field.StringField_ (Field.RadioCardField props)) ->
                        Expect.equal [ "a", "b" ] (List.map .value props.options)

                    _ ->
                        Expect.fail "expected a radio card field"
        , Test.test "required and nothing selected is invalid" <|
            \_ ->
                decodeFields (fieldsJson "true")
                    |> Validate.isValid (Time.millisToPosix 0) Locale.enAU
                    |> Expect.equal False
        , Test.test "required and an option selected is valid" <|
            \_ ->
                decodeFields (fieldsJson "true")
                    |> Fields.updateOptionField "f" { value = "a", label = Just "A" }
                    |> Validate.isValid (Time.millisToPosix 0) Locale.enAU
                    |> Expect.equal True
        , Test.test "not required and nothing selected is valid" <|
            \_ ->
                decodeFields (fieldsJson "false")
                    |> Validate.isValid (Time.millisToPosix 0) Locale.enAU
                    |> Expect.equal True
        , Test.describe "simple card view"
            [ Test.test "shows the title and description without any image parts" <|
                \_ ->
                    Card.card
                        { id = "f_a"
                        , name = "f"
                        , title = "A"
                        , description = Just "Desc"
                        , selected = True
                        , disabled = False
                        , onClick = Msg.UpdateRadioStringField "f" { value = "a", label = Just "A" }
                        }
                        |> Query.fromHtml
                        |> Expect.all
                            [ Query.has [ Selector.class "is-selected", Selector.text "A", Selector.text "Desc" ]
                            , Query.hasNot [ Selector.tag "img" ]
                            , Query.hasNot [ Selector.class "radio-card-background" ]
                            ]
            ]
        , Test.describe "image card view"
            [ Test.test "selected has the is-selected class and a checked input" <|
                \_ ->
                    card { plain | selected = True }
                        |> Expect.all
                            [ Query.has [ Selector.class "radio-card", Selector.class "is-selected" ]
                            , Query.find [ Selector.tag "input" ]
                                >> Query.has [ Selector.checked True ]
                            ]
            , Test.test "unselected has no is-selected class" <|
                \_ ->
                    card plain
                        |> Query.hasNot [ Selector.class "is-selected" ]
            , Test.test "native radio input is shown" <|
                \_ ->
                    card plain
                        |> Query.find [ Selector.tag "input" ]
                        |> Query.has [ Selector.class "radio-card-input", Selector.attribute (Html.Attributes.type_ "radio") ]
            , Test.test "optional parts are absent when not given" <|
                \_ ->
                    card plain
                        |> Expect.all
                            [ Query.hasNot [ Selector.tag "img" ]
                            , Query.hasNot [ Selector.tag "p" ]
                            , Query.hasNot [ Selector.class "radio-card-background" ]
                            ]
            , Test.test "description and background image display when given" <|
                \_ ->
                    card { plain | description = Just "Desc", backgroundImage = Just "bg.png" }
                        |> Expect.all
                            [ Query.find [ Selector.tag "p" ] >> Query.has [ Selector.text "Desc" ]
                            , Query.has [ Selector.class "radio-card-background", Selector.style "background-image" "url(\"bg.png\")" ]
                            ]
            , Test.test "selected with no selected image overlays the selected colour on the background image" <|
                \_ ->
                    card { plain | selected = True, backgroundImage = Just "bg.png" }
                        |> Query.find [ Selector.class "radio-card-background" ]
                        |> Query.has [ Selector.class "has-overlay", Selector.style "background-image" "url(\"bg.png\")" ]
            , Test.test "selected with a selected image shows it instead, without an overlay" <|
                \_ ->
                    card { plain | selected = True, backgroundImage = Just "bg.png", selectedBackgroundImage = Just "sel.png" }
                        |> Query.find [ Selector.class "radio-card-background" ]
                        |> Expect.all
                            [ Query.has [ Selector.style "background-image" "url(\"sel.png\")" ]
                            , Query.hasNot [ Selector.class "has-overlay" ]
                            ]
            , Test.test "unselected ignores the selected image" <|
                \_ ->
                    card { plain | backgroundImage = Just "bg.png", selectedBackgroundImage = Just "sel.png" }
                        |> Query.find [ Selector.class "radio-card-background" ]
                        |> Expect.all
                            [ Query.has [ Selector.style "background-image" "url(\"bg.png\")" ]
                            , Query.hasNot [ Selector.class "has-overlay" ]
                            ]
            , Test.test "label image replaces the title text and uses the label as alt" <|
                \_ ->
                    card { plain | labelImage = Just "l.png" }
                        |> Expect.all
                            [ Query.find [ Selector.tag "img" ]
                                >> Query.has [ Selector.attribute (Html.Attributes.alt "A") ]
                            , Query.hasNot [ Selector.class "has-text-weight-semibold" ]
                            ]
            ]
        ]
