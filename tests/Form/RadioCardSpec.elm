module Form.RadioCardSpec exposing (suite)

import Dict
import Expect
import Form.Field as Field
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
          { "value": "b", "label": "B", "labelImg": "b.png" }
        ] }
    ]"""


conditionalJson : String
conditionalJson =
    """[
      { "type": "text", "required": false, "key": "other", "label": "Other", "width": "100%" },
      { "type": "radio_card", "required": true, "key": "f", "label": "F", "width": "100%",
        "options": [ { "value": "a", "label": "A" }, { "value": "b", "label": "B" } ],
        "conditionalOptions": [
          { "when": { "dependsOn": "other", "equals": "x" }, "options": [ { "value": "c", "label": "C" } ] }
        ] }
    ]"""


conditionalFields : String -> Fields.Fields
conditionalFields otherValue =
    decodeFields conditionalJson
        |> Fields.updateStringField "other" otherValue


valueOf : Fields.Fields -> Maybe String
valueOf fields =
    Dict.get "f" fields |> Maybe.andThen Field.getStringValue


decodeFields : String -> Fields.Fields
decodeFields json =
    Decode.decodeString (Fields.decoder (Time.millisToPosix 0)) json
        |> Result.withDefault Dict.empty


card :
    { selected : Bool, labelImg : Maybe String, description : Maybe String, backgroundImage : Maybe String, selectedBackgroundImage : Maybe String }
    -> Query.Single Msg.Msg
card { selected, labelImg, description, backgroundImage, selectedBackgroundImage } =
    Card.imageCard
        { id = "f_a"
        , name = "f"
        , title = "A"
        , labelImg = labelImg
        , description = description
        , backgroundImage = backgroundImage
        , selectedBackgroundImage = selectedBackgroundImage
        , selected = selected
        , disabled = False
        , onClick = Msg.UpdateRadioStringField "f" { value = "a", label = Just "A" }
        }
        |> Query.fromHtml


plain : { selected : Bool, labelImg : Maybe String, description : Maybe String, backgroundImage : Maybe String, selectedBackgroundImage : Maybe String }
plain =
    { selected = False, labelImg = Nothing, description = Nothing, backgroundImage = Nothing, selectedBackgroundImage = Nothing }


suite : Test.Test
suite =
    Test.describe "Radio card field"
        [ Test.test "validates against the options currently shown" <|
            \_ ->
                let
                    isValidWith otherValue option =
                        conditionalFields otherValue
                            |> Fields.updateOptionField "f" { value = option, label = Nothing }
                            |> Validate.isValid (Time.millisToPosix 0) Locale.enAU
                in
                [ isValidWith "x" "c", isValidWith "x" "a", isValidWith "" "a", isValidWith "" "c" ]
                    |> Expect.equal [ True, False, True, False ]
        , Test.test "selection resets when it is no longer an option" <|
            \_ ->
                conditionalFields ""
                    |> Fields.updateOptionField "f" { value = "a", label = Nothing }
                    |> Fields.updateStringField "other" "x"
                    |> valueOf
                    |> Expect.equal (Just "")
        , Test.test "selection resets when the field it depends on is an option field and changes" <|
            \_ ->
                conditionalFields "x"
                    |> Fields.updateOptionField "f" { value = "c", label = Nothing }
                    |> Fields.updateOptionField "other" { value = "y", label = Nothing }
                    |> Fields.updateOptionField "other" { value = "x", label = Nothing }
                    |> valueOf
                    |> Expect.equal (Just "")
        , Test.test "reset cascades to a radio card depending on a radio card that was reset" <|
            \_ ->
                let
                    json =
                        """[
                          { "type": "text", "required": false, "key": "other", "label": "Other", "width": "100%" },
                          { "type": "radio_card", "required": false, "key": "f", "label": "F", "width": "100%",
                            "options": [ { "value": "a", "label": "A" } ],
                            "conditionalOptions": [
                              { "when": { "dependsOn": "other", "equals": "x" }, "options": [ { "value": "c", "label": "C" } ] }
                            ] },
                          { "type": "radio_card", "required": false, "key": "g", "label": "G", "width": "100%",
                            "options": [ { "value": "p", "label": "P" } ],
                            "conditionalOptions": [
                              { "when": { "dependsOn": "f", "equals": "c" }, "options": [ { "value": "z", "label": "Z" } ] }
                            ] }
                        ]"""
                in
                decodeFields json
                    |> Fields.updateStringField "other" "x"
                    |> Fields.updateOptionField "f" { value = "c", label = Nothing }
                    |> Fields.updateOptionField "g" { value = "z", label = Nothing }
                    |> Fields.updateStringField "other" "y"
                    |> (\fields -> ( valueOf fields, Dict.get "g" fields |> Maybe.andThen Field.getStringValue ))
                    |> Expect.equal ( Just "", Just "" )
        , Test.test "selection resets to empty when the default is not one of the options shown" <|
            \_ ->
                let
                    json =
                        """[
                          { "type": "text", "required": false, "key": "other", "label": "Other", "width": "100%" },
                          { "type": "radio_card", "required": false, "key": "f", "label": "F", "width": "100%", "default": "a",
                            "options": [ { "value": "a", "label": "A" } ],
                            "conditionalOptions": [
                              { "when": { "dependsOn": "other", "equals": "x" }, "options": [ { "value": "c", "label": "C" }, { "value": "d", "label": "D" } ] }
                            ] }
                        ]"""
                in
                decodeFields json
                    |> Fields.updateStringField "other" "x"
                    |> Fields.updateOptionField "f" { value = "c", label = Nothing }
                    |> Fields.updateStringField "other" "y"
                    |> valueOf
                    |> Expect.equal (Just "a")
        , Test.test "selection resets to empty when the default is not shown" <|
            \_ ->
                let
                    json =
                        """[
                          { "type": "text", "required": false, "key": "other", "label": "Other", "width": "100%" },
                          { "type": "radio_card", "required": false, "key": "f", "label": "F", "width": "100%", "default": "a",
                            "options": [ { "value": "a", "label": "A" }, { "value": "b", "label": "B" } ],
                            "conditionalOptions": [
                              { "when": { "dependsOn": "other", "equals": "x" }, "options": [ { "value": "c", "label": "C" } ] },
                              { "when": { "dependsOn": "other", "equals": "y" }, "options": [ { "value": "d", "label": "D" } ] }
                            ] }
                        ]"""
                in
                decodeFields json
                    |> Fields.updateStringField "other" "x"
                    |> Fields.updateOptionField "f" { value = "c", label = Nothing }
                    |> Fields.updateStringField "other" "y"
                    |> valueOf
                    |> Expect.equal (Just "")
        , Test.test "selection is kept when it is still an option" <|
            \_ ->
                conditionalFields "x"
                    |> Fields.updateOptionField "f" { value = "c", label = Nothing }
                    |> Fields.updateStringField "other" "x"
                    |> valueOf
                    |> Expect.equal (Just "c")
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
                    card { plain | labelImg = Just "l.png" }
                        |> Expect.all
                            [ Query.find [ Selector.tag "img" ]
                                >> Query.has [ Selector.attribute (Html.Attributes.alt "A") ]
                            , Query.hasNot [ Selector.class "has-text-weight-semibold" ]
                            ]
            ]
        ]
