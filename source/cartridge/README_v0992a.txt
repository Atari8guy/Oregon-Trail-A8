THE OREGON TRAIL A8 v0.9.9.2a - barter wording revision
All 14 offers now read 'A fellow traveller offers' followed by the
traveller's item, 'for', the player's payment, ellipsis and Y/N.
The existing first trade is 1 ox offered for 3 outfits (not the reverse).
All exchange rules, costs, inventory limits and timing are unchanged.
Successful trade message: 'You accepted the offer.'
Build: python pack_cart.py
Test: python test_0992a_barter.py (requires v0992 CAR in parent).
CPU/CIO model tests pass for both boot banks: 14 prompts, 28 accept/decline
outcomes and two no-offer outcomes per bank. Exact ROM comparison: 462
changed bytes, entirely within edited text slots and menu version label.
Mainframe, graphical artwork, save area and executable logic unchanged.
Actual Altirra rendering and physical hardware not tested in this revision.
Fresh cartridge images contain blank save journals; retain previous images.
