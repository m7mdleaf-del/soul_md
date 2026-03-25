
void main() {
  final prompt = """[PROTOCOL: ASM_INFERENCE]
## CONTEXT
- Recent Journals: [day.log]: Feeling tired.
- Current Input: "I have so much work to do."

## TASK
Analyze the user's psychological state. Look for contradictions or sharp patterns.

## OUTPUT_FORMAT
Return ONLY a valid JSON object.
Example: {"inferred_state": "User claims productivity but recent logs show sleep deprivation.", "tone": "detailed"}

Tone must be: brief, medium, or detailed.
JSON only. No preamble.""";

  // Mimic AIService.getASMResponse formatting logic
  final buffer = StringBuffer();
  buffer.write("<|im_start|>system\nYou are a background JSON generator. Output ONLY raw JSON.<|im_end|>\n");
  buffer.write("<|im_start|>user\n$prompt<|im_end|>\n");
  buffer.write("<|im_start|>assistant\n");

  final fullPrompt = buffer.toString();
  
  print("--- GENERATED PROMPT ---");
  print(fullPrompt);
  print("--- END ---");

  // Check for key ChatML markers
  bool hasSystem = fullPrompt.contains("<|im_start|>system");
  bool hasUser = fullPrompt.contains("<|im_start|>user");
  bool hasAssistant = fullPrompt.contains("<|im_start|>assistant");
  bool hasPrompt = fullPrompt.contains("[PROTOCOL: ASM_INFERENCE]");

  if (hasSystem && hasUser && hasAssistant && hasPrompt) {
    print("VERIFICATION SUCCESS: All markers and content are present.");
  } else {
    print("VERIFICATION FAILED: Missing markers.");
  }
}
