import Foundation
import TCFundamentals
import TCFireSignal

extension CustComponents {
    static func activateSystemSubcategory(configId: UUID,
        callback: @escaping (APIResponse?) -> Void) {
        let payload = ActivateSystemSubcategoryRequest(configId: configId)
        sendPost(rout, version, "activateSystemSubcategory", payload) { data in
            guard let data else { return callback(nil) }
            callback(try? decodeAPIResponse(APIResponse.self, from: data))
        }
    }
}
