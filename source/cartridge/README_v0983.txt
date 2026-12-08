THE OREGON TRAIL v0.9.8.3 - Occupation menu polish

H. High scores is now directly below option 5, followed by a blank row
and What is your choice? Both the normal and fallback text menus use
the same footer. No gameplay logic or art changes.
Build: python pack_cart.py. Test: python test_menu0983.py; python test_history.py.
Both bank tests passed for menu screen RAM, H/h, returning and mode selection.
History regression passed; mainframe and history ROM regions byte-identical.
Actual video and complete journeys not retested.
