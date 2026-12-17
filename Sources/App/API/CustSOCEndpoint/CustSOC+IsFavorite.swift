import Foundation
import TCFundamentals
import TCFireSignal

extension CustSOCComponents {

    static func isFavorite(
        socId: UUID,
        isFavorite: Bool,
        callback: @escaping ((_ resp: APIResponse?) -> ())
    ) {
        sendPost(
            rout,
            version,
            "isFavorite",
            IsFavoriteRequest(
                socId: socId,
                isFavorite: isFavorite
            )
        ) { payload in
            guard let data = payload else {
                callback(nil)
                return
            }

            do {
                callback(try decodeAPIResponse(APIResponse.self, from: data))
            }
            catch {
                print("🔴 API_DECODING_ERROR \(#function)")
                callback(nil)
            }
        }
    }

    private static var latestSOCRefresh: UUID?

    static func refreshSOCLists() {
        let session = custCatchID
        let refresh = UUID()
        latestSOCRefresh = refresh
        API.custAPIV1.sincCustConfig { response in
            guard session == custCatchID, refresh == latestSOCRefresh else { return }
            guard let response, response.status == .ok, let config = response.data else {
                showError(.generalError, "No se pudo actualizar la lista de servicios.")
                return
            }
            socsfaves = config.socsfaves
            socsgeneral = config.socsgeneral
        }
    }
}
