
import Foundation
import Supabase

final class SB {
    static let shared = SB()
    let client: SupabaseClient

    init() {
        guard
          let url = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
          let key = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String
        else {
            fatalError("Missing SUPABASE_URL or SUPABASE_ANON_KEY in Info.plist")
        }
        client = SupabaseClient(supabaseURL: URL(string: url)!, supabaseKey: key)
    }
}
