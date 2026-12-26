# Writing DARKSOLES dialogue

Open a .tres file under game/dialogue in the Godot FileSystem dock. Edit its multiline fields in the Inspector and save the resource. The scripts under types define the Inspector layout. You can leave them alone.

| Folder | What to edit |
| --- | --- |
| npcs | Visitor lines, names, choices, quest outcomes and notices. Friendly Knight groups all three appearances by layer. Highwayman handles the robbery. |
| enemies | Regular combat greetings, peaceful and angry replies before and after injury, optional speaker names and defeat lines. Bandit handles ordinary combat. Each species has its own file. |
| bosses | Boss names, phases, summons and farewells. The approach warnings live in narrative/transitions. |
| merchants | Greetings, Ask, trades, refusals, threats and parting lines. Hostile forms have separate combat files under enemies. |
| narrative | Intro, transitions, game over, combat notices, conversation buttons, chest, weapon table and boss rewards. |

## Preview

Open dialogue_preview.tscn and press F6. Choose a folder, a resource and a field. Save changes to the .tres in Godot, then use Reload in the running scene. The scene's Initial Book, Initial Cue and Sample Values are editable in the Inspector before you run it. The preview uses the portrait HUD and sample stats. Buttons illustrate the choices without triggering gameplay. Use the page and variant controls to review lines. Width and height warnings are estimates. Narrative prompts are shown as text samples, so check title cards and other special layouts in the game too.

## Conversation fields

An ordinary newline stays on the same page. Put three hyphens on a line by themselves to wait for a tap. Choices appear on the final page. Put three equals signs on a line by themselves to separate alternative readings. The game picks one alternative when the line starts. Merchant Talk Lines cycle in order with Ask.

```text
@
Who goes there?
---
@The Watcher
You carry {weapon}.
===
@The Watcher
Still here?
```

An optional first line starting with @ sets the speaker for that page. A lone @ hides the name. Omit that line to use the resource's speaker. Leave an enemy's Farewells field empty to skip their death dialogue.

Conversation pages accept {hp}, {dregs} and {weapon} for the right-hand weapon. A rogue's trade button uses the weapon in the hand being offered. Keep existing braces for values such as {price}, {target}, {amount}, {effect}, {direction} and {boss}. Those values depend on the event. Insert them anywhere in the same field.

Choice 1, 2 and 3 follow screen order. Their effects stay in the same slots even when the words change. For example, the ogre's second greeting choice leads to his Reason reply. Keep each caption short.

Tap-through pages and speaker overrides apply to conversations. Keep combat notices, names, button captions and static menu prompts short and single-purpose. Each nonempty line of Intro → Invocation fades separately.

## Validation

Run `godot --headless --script tests/dialogue.gd` in the project root to exercise every preview field and check the enemy and merchant scene links.
