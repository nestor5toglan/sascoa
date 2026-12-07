/** Pas de journalisation des coordonnées, du jeton ou des secrets. */
export async function handle(
  request: Request,
  env: Record<string, string>,
  network: typeof fetch = fetch,
): Promise<Response> {
  const origin = request.headers.get("origin") || "";
  const origins = (env.ALLOWED_ORIGINS || "")
    .split(",")
    .map((x) => x.trim())
    .filter(Boolean);
  const headers = {
    "Access-Control-Allow-Origin": origin,
    Vary: "Origin",
    "Access-Control-Allow-Headers":
      "content-type,apikey,authorization,x-client-info",
    "Access-Control-Allow-Methods": "POST,OPTIONS",
    "Content-Type": "application/json",
    "Cache-Control": "no-store",
  };
  const reply = (status: number, message: unknown) =>
    new Response(JSON.stringify(message), { status, headers });
  if (!origins.includes(origin))
    return new Response("Origin refusée", { status: 403 });
  if (request.method === "OPTIONS")
    return new Response(null, { status: 204, headers });
  if (request.method !== "POST")
    return reply(405, { error: "Méthode refusée." });
  if (
    !env.SUPABASE_URL ||
    !env.SUPABASE_SERVICE_ROLE_KEY ||
    !env.TURNSTILE_SECRET_KEY
  )
    return reply(503, { error: "Messagerie temporairement indisponible." });
  try {
    if (!request.headers.get("content-type")?.startsWith("application/json"))
      return reply(415, { error: "Format invalide." });
    // Lecture bornée même en l’absence de Content-Length.
    const reader = request.body?.getReader();
    if (!reader) return reply(400, { error: "Formulaire vide." });
    const withPhotos = new URL(request.url).searchParams.get("photos") === "1";
    const maxBody = withPhotos ? 2_900_000 : 64_000;
    const chunks: Uint8Array[] = [];
    let size = 0;
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      size += value.length;
      if (size > maxBody) {
        await reader.cancel();
        return reply(413, { error: "Formulaire trop volumineux." });
      }
      chunks.push(value);
    }
    const bytes = new Uint8Array(size);
    let offset = 0;
    for (const c of chunks) {
      bytes.set(c, offset);
      offset += c.length;
    }
    const input = JSON.parse(new TextDecoder().decode(bytes));
    if (!input || typeof input !== "object" || Array.isArray(input))
      return reply(400, { error: "Formulaire invalide." });
    const uuid =
      /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
    for (const field of ["submission_key", "notice_version"])
      if (typeof input[field] !== "string" || !uuid.test(input[field]))
        return reply(400, { error: "Recharge le formulaire puis réessaie." });
    if (input.consent !== true)
      return reply(400, {
        error: "Merci de prendre connaissance de la notice.",
      });
    const fields: Record<string, string> = {};
    for (const [key, max] of Object.entries({
      full_name: 200,
      email: 254,
      phone: 50,
      organization: 200,
      subject: 250,
      message: 10000,
    })) {
      if (typeof input[key] !== "string" || input[key].trim().length > max)
        return reply(400, { error: "Un champ est absent ou trop long." });
      fields[key] = input[key].trim();
    }
    fields.email = fields.email!.toLowerCase();
    if (!fields.full_name || !fields.subject || !fields.message || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(fields.email!)) return reply(400,{error:'Vérifie le nom, l’email, l’objet et le message.'});
    // Only directory subscriptions may carry private raster images.
    const photos: { mime_type: string; data: string }[] = [];
    if (withPhotos || input.photos !== undefined) {
      if (!withPhotos || fields.subject !== "Souscription à l’annuaire" ||
          !Array.isArray(input.photos) || input.photos.length < 1 || input.photos.length > 2)
        return reply(400, { error: "Une ou deux photos sont autorisées pour la souscription uniquement." });
      for (const photo of input.photos) {
        if (!photo || typeof photo.data !== "string" || photo.data.length > 1_398_104 ||
            typeof photo.mime_type !== "string" ||
            !["image/jpeg", "image/png", "image/webp"].includes(photo.mime_type))
          return reply(400, { error: "Photo invalide : JPEG, PNG ou WebP, 1 Mo maximum." });
        let binary: string;
        try { binary = atob(photo.data); } catch {
          return reply(400, { error: "Photo illisible." });
        }
        // Canonical base64 and file signatures; no SVG or HTML uploads.
        const valid = binary.length > 0 && binary.length <= 1_048_576 && btoa(binary) === photo.data && (
          (photo.mime_type === "image/jpeg" && binary.startsWith("\xff\xd8\xff")) ||
          (photo.mime_type === "image/png" && binary.startsWith("\x89PNG\r\n\x1a\n")) ||
          (photo.mime_type === "image/webp" && binary.startsWith("RIFF") && binary.slice(8, 12) === "WEBP")
        );
        if (!valid) return reply(400, { error: "Format de photo invalide." });
        photos.push({ mime_type: photo.mime_type, data: photo.data });
      }
    }
    if (
      typeof input.token !== "string" ||
      !input.token ||
      input.token.length > 2048
    )
      return reply(400, { error: "Vérification anti-robot requise." });
    const captchaResponse = await network(
      "https://challenges.cloudflare.com/turnstile/v0/siteverify",
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          secret: env.TURNSTILE_SECRET_KEY,
          response: input.token,
        }),
        signal: AbortSignal.timeout(10000),
      },
    );
    const captcha = await captchaResponse.json();
    if (
      !captchaResponse.ok ||
      captcha.success !== true ||
      captcha.action !== "contact-message" ||
      captcha.hostname !== new URL(origin).hostname
    )
      return reply(400, {
        error: "Vérification anti-robot expirée ou refusée. Réessaie.",
      });
    const canonical = JSON.stringify([
      input.notice_version,
      fields,
      ...(photos.length ? [photos] : []),
    ]);
    const hash = Array.from(
      new Uint8Array(
        await crypto.subtle.digest(
          "SHA-256",
          new TextEncoder().encode(canonical),
        ),
      ),
    )
      .map((x) => x.toString(16).padStart(2, "0"))
      .join("");
    const response = await network(
      `${env.SUPABASE_URL}/rest/v1/rpc/${photos.length ? "submit_contact_message_with_photos" : "submit_contact_message"}`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          apikey: env.SUPABASE_SERVICE_ROLE_KEY,
          Authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
        },
        body: JSON.stringify({
          p_key: input.submission_key,
          p_hash: hash,
          p_version: input.notice_version,
          p_name: fields.full_name,
          p_email: fields.email,
          p_phone: fields.phone,
          p_organization: fields.organization,
          p_subject: fields.subject,
          p_message: fields.message,
          ...(photos.length ? { p_photos: photos } : {}),
        }),
        signal: AbortSignal.timeout(10000),
      },
    );
    const result = await response.json();
    if (!response.ok) {
      if (result.code === "P0001")
        return reply(429, {
          error:
            "Trop de demandes pour cette adresse. Réessaie dans une heure.",
        });
      if (result.code === "22023")
        return reply(409, {
          error:
            "Le formulaire a changé, la messagerie est fermée ou cette demande a déjà été modifiée. Recharge la page.",
        });
      return reply(503, {
        error: "Enregistrement impossible pour le moment. Réessaie.",
      });
    }
    if (typeof result.reference !== "string")
      return reply(503, {
        error: "Réponse inattendue. Réessaie avec le même formulaire.",
      });
    return reply(200, { reference: result.reference, ...(photos.length ? { photo_count: photos.length } : {}) });
  } catch {
    return reply(503, {
      error: "Envoi interrompu. Tes saisies sont conservées. Réessaie.",
    });
  }
}
