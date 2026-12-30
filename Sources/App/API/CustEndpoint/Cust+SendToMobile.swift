//
//  Cust+SendToMobile.swift
//  
//
//  Created by Victor Cantu on 5/9/23.
//

import Foundation
import TCFundamentals
import TCFireSignal

extension CustComponents {
        
    static func sendToMobile(
        type: APNSNotificationType,
        subType: APNSNotificationSubType?,
        targetUser: String,
        objid: UUID,
        smallDescription: String,
        description: String,
        callback: @escaping ( (_ resp: APIResponse?) -> () )
    ) {
        
        sendPost(
            rout,
            version,
            "sendToMobile",
            SendToMobileRequest(
                type: type,
                subType: subType,
                targetUser: targetUser,
                objid: objid,
                smallDescription: smallDescription,
                description: description
            )
        ) { payload in
            
            guard let data = payload else{
                callback(nil)
                return
            }
            
            do{
                let resp = try decodeAPIResponse(APIResponse.self, from: data)
                callback(resp)
            }
            catch{
                print("🔴 API_DECODING_ERROR")
                print(error)
                callback(nil)
            }
        }
    }
    
}
