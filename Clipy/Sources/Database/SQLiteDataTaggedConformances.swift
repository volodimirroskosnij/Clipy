import SQLiteData
import Tagged

// Xcode 16.4 does not forward non-default Swift Package traits to upstream dependencies,
// so provide the upstream `Tagged` trait conformances directly for Clipy.

extension Tagged: @retroactive _OptionalPromotable where RawValue: _OptionalPromotable {}

extension Tagged: @retroactive QueryBindable where RawValue: QueryBindable {}

extension Tagged: @retroactive QueryDecodable where RawValue: QueryDecodable {}

extension Tagged: @retroactive QueryExpression where RawValue: QueryExpression {
    public var queryFragment: QueryFragment {
        rawValue.queryFragment
    }
}

extension Tagged: @retroactive QueryRepresentable where RawValue: QueryRepresentable {
    public typealias QueryOutput = Tagged<Tag, RawValue.QueryOutput>

    public var queryOutput: QueryOutput {
        QueryOutput(rawValue: rawValue.queryOutput)
    }

    public init(queryOutput: QueryOutput) {
        self.init(rawValue: RawValue(queryOutput: queryOutput.rawValue))
    }

    public static func queryFragment(decoding queryFragment: QueryFragment) -> QueryFragment {
        RawValue.queryFragment(decoding: queryFragment)
    }

    // swiftlint:disable:next identifier_name
    public static func _queryFragment(jsonEncoding queryFragment: QueryFragment) -> QueryFragment {
        RawValue._queryFragment(jsonEncoding: queryFragment)
    }

    // swiftlint:disable:next identifier_name
    public static func _queryFragment(jsonDecoding queryFragment: QueryFragment) -> QueryFragment {
        RawValue._queryFragment(jsonDecoding: queryFragment)
    }
}

extension Tagged: @retroactive SQLiteType where RawValue: SQLiteType {
    public static var typeAffinity: SQLiteTypeAffinity {
        RawValue.typeAffinity
    }
}

extension Tagged: @retroactive IdentifierStringConvertible where RawValue: IdentifierStringConvertible {
    public init?(rawIdentifier: String) {
        guard let rawValue = RawValue(rawIdentifier: rawIdentifier) else { return nil }
        self.init(rawValue)
    }

    public var rawIdentifier: String {
        rawValue.rawIdentifier
    }
}
