THE OREGON TRAIL A8 v0.9.9.2 - release candidate
User-approved v0.9.9.1 baseline; both editions played through and history read.
Only requested change: add 'A fellow traveller offers...' above every valid
barter offer. Existing Give/Get terms and Y/N prompt are unchanged. No-offer
outcomes unchanged. Menu version is now v0.9.9.2.
Build: python pack_cart.py (both 1 MiB CAR formats 42/75 in parent directory).
Test: python test_0992_barter.py (requires original v0991 CAR in parent).
Actual ROM CPU/CIO model: both boot banks, all 14 offer texts, 28 accept/decline
outcomes and two no-offer outcomes per bank compared to original. All pass.
Exactly 49 ROM payload bytes differ from v0991: two call operand bytes, menu
version digit, and appended print helper/text in previously unused space.
Mainframe, artwork, game mechanics and flash journal layout unchanged.
Fresh CAR files have blank journals; back up existing saved cartridge first.
Physical hardware and visual verification of new heading remain unperformed.
See README_v0991.txt for integration history and existing limitations.
