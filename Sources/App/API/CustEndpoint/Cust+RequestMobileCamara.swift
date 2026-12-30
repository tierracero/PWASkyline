//
//  Cust+RequestMobileCamara.swift
//  
//
//  Created by Victor Cantu on 5/2/23.
//

import Foundation
import TCFundamentals
import TCFireSignal

extension CustComponents {
    
    static func requestMobileCamara(
        type: APNSNotificationType,
        subType: APNSNotificationSubType? = nil,
        connid: String,
        eventid: UUID?,
        relatedid: UUID?,
        relatedfolio: String,
        multipleTakes: Bool,
        itemId: UUID? = nil,
        callback: @escaping ( (_ resp: APIResponse?) -> () )
    ) {
        
        sendPost(
            rout,
            version,
            "requestMobileCamara",
            RequestMobileCamaraRequst(
                type: type,
                subType: subType,
                connid: connid,
                eventid: eventid,
                relatedid: relatedid,
                relatedfolio: relatedfolio,
                multipleTakes: multipleTakes,
                itemId: itemId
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
                print(error)
                callback(nil)
            }
        }
    }
}

