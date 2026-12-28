import Foundation
import TCFundamentals
import TCFireSignal

extension CustComponents {
    static func saveSystemSubcategory(config: SystemCategories, subcategory: String, tags: ConfigServiceTags,
        callback: @escaping (APIResponse?) -> Void) {
        let payload = SaveSystemSubcategoryRequest(config: config, subcategory: subcategory, tags: tags)
        sendPost(rout, version, "saveSystemSubcategory", payload) { data in
            guard let data else { return callback(nil) }
            callback(try? decodeAPIResponse(APIResponse.self, from: data))
        }
    }
}
