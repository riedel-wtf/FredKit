# FredKit

A collection of customised Swift extensions and classes I've written over the years which might be useful for others as well. I use Swift classes such as the Date extension and rounded buttons in almost every project nowadays.

## Rounded Buttons
- Specify corner radius
- Uses advanced continous corners instead of perfectly round corners

## Date Formatting
- humanReadableDateString
- humanReadableDateAndTimeString
- shortTimeString
- shortDateString
- shortWeekDay
- shortMonth
- shortDate
- longDate
- compactDateTimeString
- isInFuture

## TimeIntervals
- nanosecond
- millisecond
- second
- minute
- hour
- day
- week
- month
- year
- decade
- century
- millenium

### Duration localization

Duration units cover all 33 locales in one sec's string catalog:
`ar`, `bs`, `bs-BA`, `ca`, `cs`, `da`, `de`, `en`, `es`, `fi`, `fr`,
`he`, `hi`, `id`, `it`, `ja`, `ko`, `la`, `nb`, `nl`, `pl`, `pt`,
`pt-BR`, `ro`, `ru`, `sl`, `sr-Latn`, `sv`, `tr`, `uk`, `vi`,
`zh-Hans`, and `zh-Hant`.

Each locale provides all 16 duration keys in `Resources/<locale>.lproj/Localizable.strings`,
including seconds, milliseconds, and nanoseconds. Regional and script variants have
explicit resource folders. English resources explicitly preserve the original labels.
When adding an app locale, add the same locale and duration keys here.

The new translations use compact [Unicode CLDR duration units](https://github.com/unicode-org/cldr-json/tree/main/cldr-json/cldr-units-full/main).
Existing translations are retained, and Latin has explicit translations because it
is not available in CLDR. The Unicode data license is in [UNICODE-LICENSE.txt](UNICODE-LICENSE.txt).
Bosnian, Czech, Polish, Russian, and Serbian Latin also use `DurationUnits.stringsdict`
so quantities such as 2, 5, 21, and fractions select the appropriate grammatical form.
These rules are formatted with the resource bundle's selected language.

## Working with Colors
- Contrast calculation (dark or light background required for a font with specific color?)
- Generate color from string

## Rounded Font
- Creates the rounded SF font version

## Simplified NSLocalizedString
Use `NSLocalizedString("hello world!")` without the additional `comment` attribute.

## Strings
- Capitalize first character of a string
- SHA1 hash
- Is string almost equal to other string?
- Subscript (get `char` at index)
- Levenshtein distance
- Get CGPath of String

## FileManager extensions
- Ensure folder exists
- documentsDirectory URL

## UIView
- snapshot `UIView`

## FredKitSubscriptionManager
Makes working with Subscriptions on iOS even easier. Uses SwiftyStoreKit and Apple‘s StoreKit under the hood.

## UITableView
registerMainBundleNibs: Register multiple cell Nibs at once.

## UIViewController
- wrappedInNavigationController
- topViewController
