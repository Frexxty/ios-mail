# iPhone Duo screenshots

These screenshots come from the real app build (Debug, Xcode 27.1, iOS 27.1 SDK) running on the iPhone Duo simulator
(iOS 27.1 runtime) on GitHub Actions. `scripts/duo/screenshots.sh` takes them, and run 50412103843 produced them.
The app runs in the Debug-only demo mode (`-DuoDemo YES`). Signing in needs Proton's private login package, so the
demo fills the real screens with sample data. All names and addresses in it are made up (example.com / example.org).
duoctl sets the hinge, and its readback of the active display, hinge angle and orientation is in the run's `raw/` folder.

The outer display is 466 × 678 pt and the inner display 951 × 669 pt in landscape.

| File | Display / pose | What it shows |
|---|---|---|
| `01-outer-mailbox.png` | outer, closed (0°) | Phone layout. Compose is pinned at the top of the vertical bar, followed by menu, search and the account avatar. The unread filter sits at the bottom with a badge. |
| `02a-inner-split-empty.png` | inner, open (180°), landscape | Split layout with the list and the empty conversation state. Compose sits in the vertical bar. |
| `02-inner-split-conversation.png` | inner, open, landscape | List next to the conversation. Top to bottom, the vertical bar holds Close, Compose (pinned), Star, then Mark unread, Archive, Trash, Move, Label and Snooze. |
| `03-inner-portrait.png` | inner, open, portrait | Portrait has horizontal bars. The system shows the sidebar and list over the conversation (see Known issues). |
| `04-book-pose.png` | inner, 127° | All three columns: folders, list and conversation, plus the vertical bar. |
| `05-inner-composer.png` | inner, open | The composer opens as a trailing sheet. Send sits in its vertical bar. |
| `06a/b/c-*.png` | inner, then outer, then inner | A conversation opened on the inner display is still open after folding, on the outer display with Back, Star and the actions in the vertical bar. It is still open after unfolding again. |
| `07-outer-selection.png` | outer | Selection mode. Exit selection is at the top of the vertical bar and Select all at the bottom. |
| `07b-outer-conversation.png` | outer | A conversation on the outer display. |
| `08-*.png` | inner, open | "Before": the same build with the split layout off (`-DuoDemoPhoneLayout YES`), which is the phone UI stretched across the inner display. |
| `09-inner-real-app-signin-stub.png` | inner, open | The app without demo mode. It stops at the stand-in sign-in screen. |

## Known issues

- At launch in landscape the system shows two columns (list and conversation), with the folders behind the sidebar
  button. After a fold or rotation it shows all three (`04`). The app asks for three columns at widths of 900 pt and
  up, but NavigationSplitView doesn't always follow at launch.
- In inner portrait (669 pt) the app asks for the conversation alone. The system still slides the sidebar and list
  over it.
- The composer's Close button doesn't show up in `05`.
