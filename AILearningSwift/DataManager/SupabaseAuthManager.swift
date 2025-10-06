//
//  SupabaseAuthManager.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 14.9.2025.
//

import Supabase
import Foundation

// Initial Supabase

//let supabase = SupabaseClient(
//    supabaseURL: URL(string:"https://zvnrposwilcaqairffnt.supabase.co")!,
//    supabaseKey: "sb_publishable_h3913pFYOHXaCRqWCzVX_w_HtQUUPYn",
//)


final class SupabaseManager{
    static let shared = SupabaseClient(
        supabaseURL: URL(string:"https://zvnrposwilcaqairffnt.supabase.co")!,
        supabaseKey: "sb_publishable_h3913pFYOHXaCRqWCzVX_w_HtQUUPYn",
    )
    private init() {}
}
