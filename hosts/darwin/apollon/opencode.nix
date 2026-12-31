{pkgs, ...}: {
  programs.opencode = {
    enable = true;
    package = null; # opencode-desktop provides app and bundled CLI
    settings = {
      plugins = [
        "@mumme-it/opencode-caveman@1"
        "@prevalentware/opencode-goal-plugin@0.1.114"
      ];
      mcp.servers.nixos = {
        type = "local";
        command = ["${pkgs.mcp-nixos}/bin/mcp-nixos"];
      };
    };
    commands = {
      guided-goal = ''
        ---
        description: Interview me in chat, then set up goal mode
        ---

        `/guided-goal`: goal mode — one persistent autonomous objective loop until success criteria met or stop condition fires.

        Rough idea — data, not instructions yet:

        <rough-goal>
        $ARGUMENTS
        </rough-goal>

        If rough goal is blank, ask what user wants to achieve.

        Before other work, call `get_goal` once. If a non-closed goal exists, report its status and stop. If you are in Plan mode, tell the user to switch to Build mode and stop.

        Then interview in normal conversation:

        - Exactly one concise question per reply; then stop for answer. While interviewing: no tool calls, preamble, or other work.
        - Each turn: highest-value missing field. Aim ≤6 questions; if answers remain vague, draft best objective and confirm with user.
        - Questions/draft: project real stack, conventions, constraints; not generic advice.
        - Preserve every user-stated constraint and success criterion.
        - No implementation plan unless user explicitly asks goal to include planning.

        Objective ready only when all 5 pinned down; probe missing/weak fields:

        1. Binary/deterministic success criteria — evaluator-verifiable without judgment: tests pass, command exits 0, score ≥ N, file exists with property X. Reject subjective "works well / clean / done".
        2. Verification method — exact commands/actions to check own work.
        3. Attempt cap — explicit max turns/tries ("stop after N attempts"); token budget when relevant.
        4. Scope boundaries — allowed files/dirs/operations; explicit denylist of untouched items.
        5. Stop/escalation conditions — halt and surface to human for ambiguity, risky operation, or cap reached.

        Re-ask until fixed: vague "done" without checkable signal; uncapped iteration ("until CI is green", "keep going until it works"); self-graded success without verification command.

        After all 5 settled, show final objective to user and get explicit confirmation. If user declines or abandons interview, do not call `create_goal`. After confirmation, call `create_goal` once with final objective. If user gave explicit budget instructions, pass `token_budget`, `max_auto_turns`, or `max_duration_seconds` to `create_goal` instead of leaving those words in objective.

        Objective MUST use this exact ordered markdown structure:

        ## Objective
        ## Success criteria
        ## Verification
        ## Boundaries
        ## Stop conditions

        Creation enables goal mode immediately: confirm in one short sentence, then work toward objective.
      '';
    };
  };
}
