import Foundation
@testable import KidEducation

/// 車車小遊戲用到的 `image` key。
enum ContentImageKeys {
    static func all() throws -> Set<String> { try RepoContent.episodes().imageKeys }
}
