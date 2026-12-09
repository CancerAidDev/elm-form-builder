module Form.Field.LegalType exposing (LegalType(..), decoder, fromString, toString)

{-| The legal or consent type a checkbox represents, so a UI can recognise it and fetch more details.


# Legal type

@docs LegalType, decoder, fromString, toString

-}

import Json.Decode as Decode
import Json.Decode.Extra as DecodeExtra


{-| -}
type LegalType
    = DataCollection
    | PrivacyPolicy


{-| -}
fromString : String -> Maybe LegalType
fromString str =
    case str of
        "data_collection" ->
            Just DataCollection

        "privacy_policy" ->
            Just PrivacyPolicy

        _ ->
            Nothing


{-| -}
toString : LegalType -> String
toString legalType =
    case legalType of
        DataCollection ->
            "data_collection"

        PrivacyPolicy ->
            "privacy_policy"


{-| -}
decoder : Decode.Decoder LegalType
decoder =
    Decode.string
        |> Decode.andThen
            (fromString >> DecodeExtra.fromMaybe "Invalid legal type")
