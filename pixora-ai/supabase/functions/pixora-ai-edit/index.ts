// Supabase Edge Function starter: pixora-ai-edit
// Deploy with: supabase functions deploy pixora-ai-edit
// Configure GEMINI_API_KEY and SUPABASE_URL / SUPABASE_ANON_KEY as function secrets.
// This starter deliberately returns 501 until auth, quota reservation, provider
// schema, safety filters, output validation and storage are implemented and tested.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors() });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);
  const auth = req.headers.get("Authorization");
  if (!auth?.startsWith("Bearer ")) return json({ error: "Sign-in required" }, 401);
  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    { global: { headers: { Authorization: auth } } },
  );
  const { data: { user }, error } = await supabase.auth.getUser();
  if (error || !user) return json({ error: "Invalid session" }, 401);
  // TODO: validate request schema and image MIME/size.
  // TODO: verify active subscription and reserve credits atomically.
  // TODO: call the selected image model using a server-side secret.
  // TODO: validate generated output, store it in a private bucket,
  //       debit/refund credits, and return a short-lived signed URL.
  return json({ error: "AI editing backend is not configured yet." }, 501);
});
function cors() {
  return { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type", "Access-Control-Allow-Methods": "POST, OPTIONS" };
}
function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: { ...cors(), "Content-Type": "application/json" } });
}
