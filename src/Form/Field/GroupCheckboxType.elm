module Form.Field.GroupCheckboxType exposing (GroupCheckboxType(..), decoder, fromString, toString)

{-| The type of a checkbox inside a checkbox group, so a UI can recognise specific kinds and fetch more details.


# Group checkbox type

@docs GroupCheckboxType, decoder, fromString, toString

-}

import Json.Decode as Decode
import Json.Decode.Extra as DecodeExtra


{-| -}
type GroupCheckboxType
    = DataCollection
    | PrivacyPolicy


{-| -}
fromString : String -> Maybe GroupCheckboxType
fromString str =
    case str of
        "data_collection" ->
            Just DataCollection

        "privacy_policy" ->
            Just PrivacyPolicy

        _ ->
            Nothing


{-| -}
toString : GroupCheckboxType -> String
toString tipe =
    case tipe of
        DataCollection ->
            "data_collection"

        PrivacyPolicy ->
            "privacy_policy"


{-| -}
decoder : Decode.Decoder GroupCheckboxType
decoder =
    Decode.string
        |> Decode.andThen
            (fromString >> DecodeExtra.fromMaybe "Invalid group checkbox type")
