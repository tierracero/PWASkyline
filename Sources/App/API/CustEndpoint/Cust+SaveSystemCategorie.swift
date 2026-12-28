import Foundation
import TCFundamentals
import TCFireSignal

extension CustComponents {
    static func saveSystemCategorie(systemCategorie: SystemCategories, subcatagories: [String],
        callback: @escaping (APIResponseGeneric<GetConfigsResponse>?) -> Void) {
        let payload = SaveSystemCategorieRequest(systemCategorie: systemCategorie, subcatagories: subcatagories)
        sendPost(rout, version, "saveSystemCategorie", payload) { data in
            guard let data else { return callback(nil) }
            callback(try? decodeAPIResponse(APIResponseGeneric<GetConfigsResponse>.self, from: data))
        }
    }
}
