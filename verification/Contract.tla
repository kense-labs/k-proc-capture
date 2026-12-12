---- MODULE Contract ----
\* sync: 6dcf8cfbc96388e6ba94b95e64b8a92a8d2f7992
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:4@6dcf8cf
\* anchor accepted: verification/model.k:4@6dcf8cf
\* anchor post: verification/model.k:4@6dcf8cf
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,4,5,6,7,8,13,14,15,16,21,22,23,24,31,32}
Observed == {3,4,5,6,7,8,13,14,15,16,21,22,23,24,31,32}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:4@6dcf8cf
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
