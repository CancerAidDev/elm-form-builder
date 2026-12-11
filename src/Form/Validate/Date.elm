module Form.Validate.Date exposing (dateValidator)

import Form.Field as Field
import Form.Field.FieldType as FieldType
import Form.Validate.Types as ValidatorTypes
import Iso8601
import Time


{-| Validator API for IOS 8601 dates. A date outside the field's min/max is rejected.
Relative limits (offsets and ages) are worked out from the given current time.
-}
dateValidator : Time.Posix -> ValidatorTypes.Validator
dateValidator now _ field =
    Iso8601.toTime (Field.getStringValue_ field)
        |> Result.mapError (always ValidatorTypes.InvalidDate)
        |> Result.andThen
            (\parsed ->
                if isOutOfRange now field then
                    Err ValidatorTypes.DateOutOfRange

                else
                    Ok (Field.updateParsedDateValue parsed field)
            )


isOutOfRange : Time.Posix -> Field.StringField -> Bool
isOutOfRange now field =
    case field of
        Field.DateField { tipe } ->
            let
                day : String
                day =
                    String.left 10 (Field.getStringValue_ field)

                belowMin : Bool
                belowMin =
                    limit now tipe.min
                        |> Maybe.map (\min -> day < min)
                        |> Maybe.withDefault False

                aboveMax : Bool
                aboveMax =
                    limit now tipe.max
                        |> Maybe.map (\max -> day > max)
                        |> Maybe.withDefault False
            in
            belowMin || aboveMax

        _ ->
            False


limit : Time.Posix -> Maybe FieldType.DateConfig -> Maybe String
limit now =
    Maybe.map (FieldType.dateConfigToString now)
