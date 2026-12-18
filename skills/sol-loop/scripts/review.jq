# Slurp exactly one document. Never emit a partial verdict.
def text: type == "string" and test("\\S") and (test("[[:cntrl:]]") | not);
def sid: text and test("^S[1-9][0-9]*$");
def finding:
  keys == ["claim","fix","id","line","path","severity"]
  and (.id | sid) and (.severity | IN("blocker","should","pre-existing","nit"))
  and (.line | type == "number" and . >= 1 and floor == .)
  and all(.claim,.path,.fix; text);
def update:
  keys == ["id","reason","status"] and (.id | sid)
  and (.status | IN("resolved","still open")) and (.reason | text);
def valid:
  keys == ["findings","updates","verdict"]
  and (.verdict | IN("APPROVE","CHANGES"))
  and (.findings | type == "array" and all(.[]; finding))
  and (.updates | type == "array" and all(.[]; update))
  and ($open | type == "array") and (([.updates[].id] | sort) == ($open | sort))
  and ([.findings[].id,.updates[].id] | length == (unique | length))
  and ((.verdict == "CHANGES") ==
       (any(.findings[]; .severity == "blocker" or .severity == "should")
        or any(.updates[]; .status == "still open")));
if length != 1 or (.[0] | valid | not) then error("incomplete or inconsistent review")
else .[0] |
  "VERDICT: \(.verdict)",
  (.updates[] | "\(.id) \(.status): \(.reason)"),
  (.findings[] | "\(.id) [\(.severity)] \(.path):\(.line) \(.claim) Fix: \(.fix)")
end
