import "server-only";

/**
 * Honest status of the AI engine for this deployment. The planning/build agent is
 * not implemented yet, so `ready` stays false regardless of keys. The UI uses this
 * to explain why nothing is generating instead of pretending.
 */
export function aiEngineStatus() {
  const providers = [process.env.ANTHROPIC_API_KEY && "Claude", process.env.OPENAI_API_KEY && "OpenAI"].filter(
    Boolean,
  ) as string[];
  return { ready: false as boolean, providers };
}
