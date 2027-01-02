# For Wine: a comment on bug 59432 (the video fault behind the one changed byte)

> **Posted 2027-01-01** (2027-01-02 04:45 UTC) on James's word ("Post it"), as
> [comment 8 of bug 59432](https://bugs.winehq.org/show_bug.cgi?id=59432#c8), by the account that filed bug 60262, through Bugzilla's REST
> interface. Read back after posting: the text on the bug equals the text between the two lines below, character
> for character, and it is there once. Nothing was attached and no field of the bug was changed. The note
> below is the draft's, kept as it was written before the post.

**For James, not part of what is pasted.** This is the report HD8 asks for
(`../../docs/plans/surviving-the-aftermath-install.md`, section 6). Drafted 2027-01-01; nothing of it has been
posted.

- **It is a comment, not a new report.** Wine's tracker already holds this fault:
  [bug 59432](https://bugs.winehq.org/show_bug.cgi?id=59432), "MediaFoundation does not set
  D3D11_RESOURCE_MISC_FLAG for textures" (component mfplat, macOS, DXMT, a Unity game; opened 2026-02-20, still
  UNCONFIRMED, last changed 2026-07-30). In its comment 1 Wine's Media Foundation maintainer asks which flags
  are not set, and when. Nobody has answered that. Our trace does. A second report of the same fault would be
  closed as a duplicate.
- **It offers a finding and no code.** Wine's Developer FAQ says, in answer to "Can I contribute code generated
  by a Large Language Model (LLM) tool?": "No." (read 2027-01-01 from the wiki of `wine/wine` on
  gitlab.winehq.org). So the comment names functions and the order of calls, describes our one-byte test in a
  sentence, and does not paste `tools/mfreadwrite-shared.patch` or link it. It says at its top that the work was
  AI-assisted.
- **How it is posted.** In a browser, signed in to bugs.winehq.org with the account that filed bug 60262: open the bug,
  paste the text between the two lines below into "Additional Comments", change no other field, Save Changes.
  Or say the word and I post it through Bugzilla's REST interface, as the attachment on bug 60262 was.
- **Attach nothing.** The trace it quotes (`game3-trace.log`, 8.9 MB, in the probes' `sta-ap/sitting-20261222/`
  folder of the Studio's workspace) holds this Mac's account name 5 times. The lines quoted below hold pointer
  values only.
- **It names the game and no project.** Nothing in it links to this repository. Say so if you want a link.

Everything between the two lines is the comment (about 450 words). Bugzilla shows plain text, so it has no
markdown.

---

This answers the question in comment 1 (which flags are not set, and when) for a second Unity game, from a +mfplat trace.

Disclosure: this was investigated with heavy AI assistance. It is a finding, not a patch, and nothing below is code offered to Wine.

Setup: Surviving the Aftermath (Steam app 684450, Unity 2020.3.14f1), Wine 11.0 with DXMT v0.80, macOS 27.3 on Apple silicon (x86_64 under Rosetta 2). The intro and the menu's background video are black, and the game logs "Got null handle from IDXGIResource::GetSharedHandle." about 30 times a second.

What the trace shows, in order:

1. The game creates the reader with MFCreateSourceReaderFromMediaSource. Its attributes are MF_SOURCE_READER_DISABLE_DXVA=0, MF_READWRITE_ENABLE_HARDWARE_TRANSFORMS=1, MF_SOURCE_READER_ENABLE_ADVANCED_VIDEO_PROCESSING=1, MF_SOURCE_READER_D3D11_BIND_FLAGS=8, MF_XVP_DISABLE_FRC=1, MF_READER_WRITER_D3D_MANAGER and MF_SOURCE_READER_ASYNC_CALLBACK. Neither MF_SA_D3D11_SHARED nor MF_SA_D3D11_SHARED_WITHOUT_MUTEX is among them.

2. The reader initialises its own allocator for the video stream (InitializeSampleAllocatorEx with 2, 8). Its attributes come from source_reader_create_sample_allocator_attributes(), which looks for the two MF_SA_D3D11_SHARED* values in the reader's attributes only. They are not there, so this allocator's textures get no shared flag.

3. After that, the game calls GetServiceForStream(0, GUID_NULL, IID_IMFTransform), gets the video processor, and on the store from its GetOutputStreamAttributes() sets MF_SA_D3D11_USAGE=0, MF_SA_D3D11_BINDFLAGS=520 and MF_SA_D3D11_SHARED_WITHOUT_MUTEX=1:

   mfattributes_SetUINT32 0000000061AF8DB0, MF_SA_D3D11_SHARED_WITHOUT_MUTEX, 1.

4. The video processor's allocator is initialised with that store (InitializeSampleAllocatorEx 6, 10, 0000000061AF8DB0), so its textures do get D3D11_RESOURCE_MISC_SHARED. This is the case comment 1 describes, and it works.

5. In media_stream_pop_response() the reader then copies every output sample into a sample of its own allocator (source_reader_copy_sample_buffer) and hands that one to the application. The trace shows both allocators allocating, and the copies. So the application receives the unshared texture of step 2, and DXMT answers GetSharedHandle on it with S_OK and a NULL handle.

So the flag is set where the application asked for it, and the sample that reaches the application comes from a different allocator, one that only looks at the reader's own attributes.

A test of this, not a proposed fix: in the compiled mfreadwrite.dll of that Wine 11.0 we changed one value, so that the allocator of step 2 is always initialised with MF_SA_D3D11_SHARED_WITHOUT_MUTEX. The videos then play, in the right colours, and the log line is gone. Seen on two installs.

The commit linked in comment 4 (164af86dd770 in Valve's tree, "mfreadwrite/reader: Rely on the video processor sample allocator") removes the reader's allocator and this copy, which fits the above. Both are still in wine-11.0 and in master at 4b6832c74120 (2026-12-23): source_reader_create_sample_allocator_attributes(), source_reader_setup_sample_allocator(), and the copy in media_stream_pop_response().

Not known to us: what Windows does here. We ran no test on Windows. That the game sets the flag only on the video processor's output suggests it expects the samples it reads to carry it.

---

## What each statement rests on (for your review, not for the comment)

| Statement | Rests on | Read or measured |
|---|---|---|
| Bug 59432 exists, is open, and its comment 1 asks the question | Bugzilla's REST interface, the bug and its 8 comments | read 2027-01-01 |
| No other open report covers it | quick searches of every component for `mfreadwrite` (39 bugs), `MF_SA_D3D11_SHARED` (0), `GetSharedHandle` (15) and the game's name (1, about quitting). Bug 50277 and the reports gathered under it are about Wine's own Direct3D, where `GetSharedHandle` is a stub (bug 56780, comment 1); DXMT gives a handle for a shared texture, so they are a different fault | read 2027-01-01 |
| The game's attributes on the reader (step 1) | `game3-trace.log` lines 157 to 170: every `Set` call on the store later handed to `MFCreateSourceReaderFromMediaSource` (line 987) | measured 2026-12-22, read again 2027-01-01 |
| The reader's allocator and where its attributes come from (step 2) | trace line 1950; `dlls/mfreadwrite/reader.c` at tag `wine-11.0`, lines 1954 to 1972 and 1974 to 2017 (the file's sha256 is the one `tools/mfreadwrite-shared.patch` names) | measured; source read 2027-01-01 |
| The game's three values on the video processor's output (step 3) | trace lines 1987 to 1997; the second video repeats it at 47414 to 47423 | measured |
| The order: step 2 before step 3 | trace line 1950 before line 1996 | measured |
| The video processor's allocator gets the shared flag (step 4) | trace line 2532; `dlls/mfplat/sample.c` at `wine-11.0`, lines 1473 to 1476 | measured; source read 2027-01-01 |
| The copy (step 5) | `reader.c` lines 432 and 1234 to 1239; in the trace, 125 allocations on the reader's allocator of the first video and 245 `CopyToBuffer` lines | source read; measured |
| DXMT's answer | DXMT tag `v0.80`, `src/d3d11/d3d11_texture_device.cpp`, `GetSharedHandle` (lines 259 to 267) | read 2027-01-01 |
| "about 30 times a second" | the sitting's note: 153 lines in 5 s; 3,039 lines in the ten-minute session's log | measured 2026-12-22 |
| The one-byte test and "two installs" | the probe wrapper on 2026-12-22 (James: "video is workgin") and the installed wrapper at HL1 on 2026-12-27 ("Intro played", 0 such lines in the log) | seen by James; the log |
| Valve's commit and what it removes | the commit's patch from github.com/ValveSoftware/wine: 143 lines removed, none added, dated 2024-03-04 | read 2027-01-01 |
| Still in `master` | `reader.c` at `4b6832c74120862389b8a273a68a00efd1fbc288`, the newest commit on 2027-01-01 (dated 2026-12-23): the function at line 2023, the copy at line 1289. Two searches of Wine's merge requests for the commit's title found none | read 2027-01-01 |
| What Windows does | nothing. Microsoft's page for the attribute says only that it can be set on the allocator | the page read 2027-01-01 |

## Seen and left out of the comment

- **The reader writes over one of the game's values.** The game sets `MF_SA_D3D11_BINDFLAGS` to 520 on the video
  processor's output (trace line 1995); ten milliseconds later Wine's reader sets it to 8 there (line 2519), from
  the reader's `MF_SOURCE_READER_D3D11_BIND_FLAGS` (`reader.c`, `transform_entry_initialize_attributes`). Whether
  Windows does the same is not known, and nothing was seen to go wrong from it, so it is not in the comment.
- **The memory growth of the bug's comment 5** (with Valve's commit applied, in two other games). Not measured
  here.
- **What this means for the project.** If Wine takes a change like Valve's, a later engine needs no changed
  byte. `tools/fit-wrapper.sh` changes the byte only in the one pinned engine's file, so nothing has to be done
  when that day comes but to pin the new engine.
