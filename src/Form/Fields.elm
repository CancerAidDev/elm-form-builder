module Form.Fields exposing
    ( Fields
    , decoder, encode
    , updateBoolField, updateCheckboxGroupField, updateFieldRemoteOptions, updateIntegerField, updateOptionField, updateRadioBoolField, updateRadioEnumField, updateStringField, updateMultiStringOptionField, updateShowDropdown, resetValueToDefault, updateSearchbar, updateTags, updateTagInput
    , hasCheckboxConsentField, isEnabled, isShown
    , resolveStringFieldOptions
    )

{-| Fields.


# Fields

@docs Fields


# Json

@docs decoder, encode


# Update helpers

@docs updateBoolField, updateCheckboxGroupField, updateFieldRemoteOptions, updateIntegerField, updateOptionField, updateRadioBoolField, updateRadioEnumField, updateStringField, updateMultiStringOptionField, updateShowDropdown, resetValueToDefault, updateSearchbar, updateTags, updateTagInput


# Predicates

@docs hasCheckboxConsentField, isEnabled, isShown


# Option content

@docs resolveStringFieldOptions

-}

import Dict
import Form.Field as Field
import Form.Field.FieldType as FieldType
import Form.Field.Json as FieldJson
import Form.Field.Option as Option
import Form.Field.RadioCardOption as RadioCardOption
import Form.Field.RadioEnum as RadioEnum
import Http.Detailed as HttpDetailed
import Json.Decode as Decode
import Json.Decode.Extra as DecodeExtra
import Json.Encode as Encode
import Maybe.Extra as MaybeExtra
import RemoteData
import Time


{-| -}
type alias Fields =
    Dict.Dict String Field.Field


{-| -}
decoder : Time.Posix -> Decode.Decoder (Dict.Dict String Field.Field)
decoder time =
    DecodeExtra.indexedList (FieldJson.decoder time)
        |> Decode.map Dict.fromList


{-| -}
encode : Fields -> Dict.Dict String Encode.Value
encode =
    Dict.foldl
        (\key field ( dict, dictFields ) ->
            case Field.dictFieldKey key of
                Just ( fieldKey, dictFieldKey ) ->
                    ( dict
                    , Dict.update fieldKey
                        (\maybeDictField ->
                            case maybeDictField of
                                Nothing ->
                                    Just <| Dict.singleton dictFieldKey (Field.encode field)

                                Just dictField ->
                                    Just <| Dict.insert dictFieldKey (Field.encode field) dictField
                        )
                        dictFields
                    )

                Nothing ->
                    ( Dict.insert key (Field.encode field) dict, dictFields )
        )
        ( Dict.empty, Dict.empty )
        >> (\( dict, dictFields ) ->
                Dict.union dict (Dict.map (\_ -> Encode.dict identity identity) dictFields)
           )


{-| -}
resetValueToDefault : String -> Fields -> Fields
resetValueToDefault key =
    Dict.update key (Maybe.map Field.resetValueToDefault)
        >> updateEnabledByFields


{-| -}
updateStringField : String -> String -> Fields -> Fields
updateStringField key value =
    Dict.update key (Maybe.map (Field.updateStringValue value))
        >> updateEnabledByFields
        >> updateHiddenByFields


{-| -}
updateMultiStringOptionField : String -> Option.Option -> Bool -> Fields -> Fields
updateMultiStringOptionField key option checked =
    Dict.update key (Maybe.map (Field.updateMultiStringOption option checked))
        >> updateEnabledByFields


{-| -}
updateOptionField : String -> Option.Option -> Fields -> Fields
updateOptionField key value =
    Dict.update key (Maybe.map (Field.updateStringValue value.value))
        >> updateEnabledByFields


{-| -}
updateBoolField : String -> Bool -> Fields -> Fields
updateBoolField key value =
    Dict.update key (Maybe.map (Field.updateBoolValue value))
        >> updateEnabledByFields
        >> updateHiddenByFields


{-| -}
updateCheckboxGroupField : String -> String -> Bool -> Fields -> Fields
updateCheckboxGroupField groupKey checkboxKey value =
    Dict.update groupKey (Maybe.map (Field.updateCheckboxGroupValue checkboxKey value))
        >> updateEnabledByFields
        >> updateHiddenByFields


{-| -}
updateRadioEnumField : String -> RadioEnum.Value -> Fields -> Fields
updateRadioEnumField key value =
    Dict.update key (Maybe.map (Field.updateRadioEnumValue (Just value)))
        >> updateEnabledByFields


{-| -}
updateRadioBoolField : String -> Bool -> Fields -> Fields
updateRadioBoolField key value =
    Dict.update key (Maybe.map (Field.updateRadioBoolValue (Just value)))
        >> updateEnabledByFields
        >> updateHiddenByFields


{-| -}
updateEnabledByFields : Fields -> Fields
updateEnabledByFields fields =
    -- Fold through list sorted by order so that enabledBy field has to precede the field
    Dict.toList fields
        |> List.sortBy (Tuple.second >> Field.getOrder)
        |> List.foldl
            (\( key, field ) acc ->
                Dict.insert key (updateFieldRequired acc field) acc
            )
            Dict.empty


{-| -}
updateHiddenByFields : Fields -> Fields
updateHiddenByFields fields =
    let
        updateHiddenField : Field.Field -> Field.Field
        updateHiddenField field =
            case Field.getUnhiddenBy field of
                Just unHiddenByKey ->
                    if
                        getTriggersByValue unHiddenByKey fields
                            |> Maybe.withDefault True
                    then
                        field

                    else
                        Field.resetValueToDefault field

                Nothing ->
                    field
    in
    Dict.toList fields
        |> List.map
            (\( key, field ) ->
                ( key, updateHiddenField field )
            )
        |> Dict.fromList


{-| Radio card options with their first matching variant applied (display only, values never change).
-}
resolveStringFieldOptions : Fields -> Field.StringField -> Field.StringField
resolveStringFieldOptions fields stringField =
    case stringField of
        Field.RadioCardField properties ->
            let
                lookup key =
                    Dict.get key fields |> Maybe.andThen Field.getStringValue
            in
            Field.RadioCardField { properties | options = List.map (RadioCardOption.resolve lookup) properties.options }

        _ ->
            stringField


{-| -}
updateFieldRequired : Fields -> Field.Field -> Field.Field
updateFieldRequired fields field =
    case Field.getEnabledBy field of
        Just enabledBy ->
            let
                enabled =
                    getTriggersByValue enabledBy fields
                        |> Maybe.withDefault True
            in
            if not enabled then
                Field.resetValueToDefault field

            else
                field

        Nothing ->
            field


{-| -}
updateIntegerField : String -> String -> Fields -> Fields
updateIntegerField key value =
    Dict.update key (Maybe.map (Field.updateIntegerValue value))


{-| -}
updateFieldRemoteOptions : String -> RemoteData.RemoteData (HttpDetailed.Error String) (List Option.Option) -> Fields -> Fields
updateFieldRemoteOptions key options =
    Dict.update key (Maybe.map (Field.updateRemoteOptions options))


{-| -}
updateTags : Bool -> String -> String -> Fields -> Fields
updateTags addTag key value =
    Dict.update key (Maybe.map (Field.updateTagsValue addTag value))
        >> updateEnabledByFields


{-| -}
updateTagInput : String -> String -> Fields -> Fields
updateTagInput key value =
    Dict.update key (Maybe.map (Field.updateTagsInputBarValue value))
        >> updateEnabledByFields


{-| -}
updateShowDropdown : String -> Bool -> Fields -> Fields
updateShowDropdown key showDropdown =
    Dict.update key (Maybe.map (Field.updateShowDropdown showDropdown))
        >> updateEnabledByFields


{-| -}
updateSearchbar : String -> String -> Fields -> Fields
updateSearchbar key value =
    Dict.update key (Maybe.map (Field.updateSearchableSelectInput value))
        >> updateEnabledByFields


{-| -}
hasCheckboxConsentField : Fields -> Bool
hasCheckboxConsentField fields =
    Dict.values fields
        |> List.any (Field.getType >> (==) (FieldType.BoolType (FieldType.CheckboxType FieldType.CheckboxConsent)))


{-| -}
isEnabled : Fields -> Field.Field -> Bool
isEnabled fields field =
    let
        isDisabledField =
            (Field.getProperties field).disabled

        byFieldIsEnabled =
            case Field.getEnabledBy field of
                Just key ->
                    getTriggersByValue key fields
                        |> Maybe.withDefault True

                Nothing ->
                    True
    in
    not isDisabledField && byFieldIsEnabled


{-| -}
isShown : Fields -> Field.Field -> Bool
isShown fields field =
    let
        isHiddenField =
            (Field.getProperties field).hidden

        byFieldIsShown =
            case Field.getUnhiddenBy field of
                Just key ->
                    getTriggersByValue key fields
                        |> Maybe.withDefault True

                Nothing ->
                    True
    in
    not isHiddenField && byFieldIsShown


{-| -}
getTriggersByValue : String -> Fields -> Maybe Bool
getTriggersByValue key fields =
    case Dict.get key fields of
        Just (Field.BoolField_ (Field.RadioBoolField { value })) ->
            case value of
                Nothing ->
                    Just False

                Just bool ->
                    Just bool

        Just (Field.BoolField_ (Field.CheckboxField { value })) ->
            Just value

        Just (Field.GroupField_ (Field.CheckboxGroupField { checkboxes })) ->
            Just (List.any .value checkboxes)

        Just (Field.IntegerField_ field) ->
            Just
                (Field.getIntegerValue (Field.IntegerField_ field) |> MaybeExtra.isJust)

        Just field ->
            Field.getStringValue field
                |> Maybe.map (\value -> String.length value > 0 && value /= Field.nullableOptionValue)

        _ ->
            Nothing
