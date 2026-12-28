import Foundation
import TCFundamentals
import TCFireSignal

extension CustComponents {
    static func suspendSystemSubcategory(configId: UUID,
        callback: @escaping (APIResponse?) -> Void) {
        let payload = SuspendSystemSubcategoryRequest(configId: configId)
        sendPost(rout, version, "suspendSystemSubcategory", payload) { data in
            guard let data else { return callback(nil) }
            callback(try? decodeAPIResponse(APIResponse.self, from: data))
        }
    }
}
