import Foundation
import TCFundamentals
import TCFireSignal

extension CustComponents {
    static func removeSystemSubcategory(configId: UUID,
        callback: @escaping (APIResponse?) -> Void) {
        let payload = RemoveSystemSubcategoryRequest(configId: configId)
        sendPost(rout, version, "removeSystemSubcategory", payload) { data in
            guard let data else { return callback(nil) }
            callback(try? decodeAPIResponse(APIResponse.self, from: data))
        }
    }
}
