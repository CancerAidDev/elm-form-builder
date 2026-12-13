module Form.Validate.DateSpec exposing (suite)

import Expect
import Form.Field as Field
import Form.Field.FieldType as FieldType
import Form.Field.Json as Json
import Form.Locale as Locale
import Form.Validate.HelperSpec as HelperSpec
import Form.Validate.StringField as StringField
import Form.Validate.Types as Types
import Iso8601
import Json.Decode as Decode
import Test
import Time


suite : Test.Test
suite =
    Test.describe "Form.Validate.Date"
        [ Test.describe "validate"
            [ HelperSpec.simpleFieldTest (FieldType.DateType FieldType.datePast)
                (HelperSpec.dateField FieldType.datePast)
                { valid = [ { value = "2022-05-30", name = "Simple date" } ]
                , invalid = [ { value = "asdf", error = Types.InvalidDate, name = "Text as date" } ]
                , locale = Locale.enAU
                }
            , HelperSpec.simpleFieldTest (FieldType.DateType FieldType.dateOfBirth)
                (HelperSpec.dateField FieldType.dateOfBirth)
                { valid = [ { value = "2022-05-30", name = "Simple date" } ]
                , invalid = [ { value = "asdf", error = Types.InvalidDate, name = "Text as date" } ]
                , locale = Locale.enAU
                }
            , HelperSpec.simpleFieldTest (FieldType.DateType FieldType.dateFuture)
                (HelperSpec.dateField FieldType.dateFuture)
                { valid = [ { value = "2025-05-30", name = "Simple date" } ]
                , invalid = [ { value = "asdf", error = Types.InvalidDate, name = "Text as date" } ]
                , locale = Locale.enAU
                }
            , HelperSpec.simpleFieldTest (FieldType.DateType FieldType.dateDefault)
                (HelperSpec.dateField FieldType.dateDefault)
                { valid = [ { value = "2022-05-30", name = "Simple date" } ]
                , invalid = [ { value = "asdf", error = Types.InvalidDate, name = "Text as date" } ]
                , locale = Locale.enAU
                }
            ]
        , Test.describe "min, max and age limits"
            [ Test.test "a date before an absolute min is out of range" <|
                \_ ->
                    check (dateField (Just (FieldType.DateAbsolute (absolute "2000-01-01"))) Nothing "1999-12-31")
                        |> Expect.equal (Err Types.DateOutOfRange)
            , Test.test "a date on the absolute min is valid" <|
                \_ ->
                    check (dateField (Just (FieldType.DateAbsolute (absolute "2000-01-01"))) Nothing "2000-01-01")
                        |> Expect.equal (Ok ())
            , Test.test "a date on the absolute max is valid" <|
                \_ ->
                    check (dateField Nothing (Just (FieldType.DateAbsolute (absolute "2010-06-30"))) "2010-06-30")
                        |> Expect.equal (Ok ())
            , Test.test "a date after an absolute max is out of range" <|
                \_ ->
                    check (dateField Nothing (Just (FieldType.DateAbsolute (absolute "2010-06-30"))) "2010-07-01")
                        |> Expect.equal (Err Types.DateOutOfRange)
            , Test.test "no limits means no range error" <|
                \_ ->
                    check (dateField Nothing Nothing "1800-01-01")
                        |> Expect.equal (Ok ())
            , Test.test "offset limits are worked out from the current time" <|
                \_ ->
                    let
                        json =
                            """{"required": true, "key": "dob", "label": "DOB", "type": "date_birth", "width": "100%", "invalidMessage": "Too young"}"""

                        decoded =
                            Decode.decodeString (Json.decoder (Time.millisToPosix 0) 0) json
                                |> Result.toMaybe
                                |> Maybe.map Tuple.second
                    in
                    case decoded of
                        Just (Field.StringField_ (Field.DateField p)) ->
                            ( check (Field.DateField { p | value = "2020-01-01" })
                            , check (Field.DateField { p | value = "1960-01-01" })
                            )
                                |> Expect.equal ( Err Types.DateOutOfRange, Ok () )

                        _ ->
                            Expect.fail "expected a date field"
            , Test.test "min and max age from JSON are checked against the time given to validate" <|
                \_ ->
                    let
                        now =
                            absolute "2024-06-15"

                        json =
                            """{"required": true, "key": "dob", "label": "DOB", "type": "date", "width": "100%", "minAge": 18, "maxAge": 65}"""

                        decoded =
                            Decode.decodeString (Json.decoder now 0) json
                                |> Result.toMaybe
                                |> Maybe.map Tuple.second
                    in
                    case decoded of
                        Just (Field.StringField_ (Field.DateField p)) ->
                            [ "2006-06-15" -- turns 18 today
                            , "2006-06-16" -- turns 18 tomorrow
                            , "1958-06-16" -- 65 until tomorrow
                            , "1958-06-15" -- turned 66 today
                            ]
                                |> List.map (\value -> checkAt now (Field.DateField { p | value = value }))
                                |> Expect.equal [ Ok (), Err Types.DateOutOfRange, Ok (), Err Types.DateOutOfRange ]

                        _ ->
                            Expect.fail "expected a date field"
            , Test.test "setMinAge and setMaxAge are checked against the time given to validate" <|
                \_ ->
                    let
                        now =
                            absolute "2024-06-15"

                        props =
                            Field.dateDefault
                                |> Field.setMinAge 18
                                |> Field.setMaxAge 65
                    in
                    [ "2006-06-15", "2006-06-16", "1958-06-16", "1958-06-15" ]
                        |> List.map (\value -> checkAt now (Field.DateField { props | value = value }))
                        |> Expect.equal [ Ok (), Err Types.DateOutOfRange, Ok (), Err Types.DateOutOfRange ]
            , Test.test "an out of range date uses the invalid message" <|
                \_ ->
                    StringField.errorToMessage Locale.enAU
                        (Field.DateField { dateDefault | invalidMessage = Just "Too young" })
                        Types.DateOutOfRange
                        |> Expect.equal "Too young"
            , Test.test "an out of range date falls back to the default message" <|
                \_ ->
                    StringField.errorToMessage Locale.enAU (Field.DateField dateDefault) Types.DateOutOfRange
                        |> Expect.equal "Date is outside the allowed range"
            ]
        ]


absolute : String -> Time.Posix
absolute iso =
    Iso8601.toTime iso |> Result.withDefault (Time.millisToPosix 0)


dateDefault : Field.DateFieldProperties
dateDefault =
    Field.dateDefault


dateField : Maybe FieldType.DateConfig -> Maybe FieldType.DateConfig -> String -> Field.StringField
dateField min max value =
    Field.DateField
        { dateDefault
            | value = value
            , tipe = { min = min, max = max, default = Nothing }
        }


checkAt : Time.Posix -> Field.StringField -> Result Types.StringFieldError ()
checkAt now field =
    StringField.validate now Locale.enAU field |> Result.map (always ())


check : Field.StringField -> Result Types.StringFieldError ()
check =
    checkAt (Time.millisToPosix 0)
