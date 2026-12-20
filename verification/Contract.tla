---- MODULE Contract ----
\* sync: ff919a41c0adb366dddd59a10be398de2b49533e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:4@ff919a4
\* anchor accepted: verification/model.k:4@ff919a4
\* anchor post: verification/model.k:4@ff919a4
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,3,5,7,9,11,13,15,17,25,27,29,39,45,51,63}
Observed == {1,3,5,7,9,11,13,15,17,25,27,29,39,45,51,63}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:4@ff919a4
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
