# DISCLAIMER
THIS IS AN EXPERIMENTAL BRANCH, NOT INTENDED FOR USE RIGHT NOW! While it is being actively worked on, until it is considered "ready", we'd recommend using the main branch.

Any and all content presented in this repository is presented for informational and educational purposes only. Commercial usage is expressly prohibited. Sonic Retro claims no ownership of any code in these repositories. You assume any and all responsibility for using this content responsibly. Sonic Retro claims no responsibiliy or warranty.

# Split Structure
## `Code` Folder & Subfolders
`Code` is where most of the game's programming is located, itself divided into several subfolders for organizational reasons:
* `Core`: High-level functions, as well as common Genesis/Mega Drive SDK components.
* `Decompression`: The game's various compression formats (Nemesis, Enigma, Kosinski, and Kosinski Moduled).
* `Objects (Common)`: High-level functions for the game's objects.
* `Objects`: Game objects. Due to the large volume of objects in _Sonic 3_/_Sonic & Knuckles_, all of them are prefixed either with their zone name, or type (e.g. "Enemy" marks badnik objects).
* `Screen Events`: Level scrolling, this is also where stuff such as level transitions are stored.
* `Screens`: Game modes.

## `Sonic3_Alone` Build Flag
This branch introduces a new build flag, `Sonic3_Alone`, which allows for differences between _Sonic 3_ and _Sonic & Knuckles_ to be documented without resorting to duplicate files. When set to 0, _Sonic & Knuckles_ code will be assembled, and when set to 1, _Sonic 3_ code will be assembled. For consistency, in any if/else block, _Sonic 3_ code will be listed, followed by _Sonic & Knuckles_.

The `jsr_`, `jmp_`, and `lea_` pseudo-instructions were added for instances where relative-length commands were extended to absolute-length, similar to the `lea_` macro in _Sonic 2_.
