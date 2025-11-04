import Foundation
import Supabase

class SupabaseService {
    static let shared = SupabaseService()

    let client: SupabaseClient

    private init() {
        // TODO: Replace with your Supabase URL and anon key
        let supabaseURL = URL(string: "https://wppfzlbjfpiojcnxvsqt.supabase.co")!
        let supabaseKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndwcGZ6bGJqZnBpb2pjbnh2c3F0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIyODQ1ODgsImV4cCI6MjA3Nzg2MDU4OH0.XWZrp5WQ87xFRqk_0ItQaneJk3vI_iuXJdSbuhplJvc"

        client = SupabaseClient(
            supabaseURL: supabaseURL,
            supabaseKey: supabaseKey
        )
    }
}
