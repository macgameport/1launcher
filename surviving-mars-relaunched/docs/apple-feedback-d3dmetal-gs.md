# Draft for Apple: D3DMetal 3.0 faults at start on upstream Wine 10.5 and later

**For James, not part of what is pasted.** This is the report D20 asks for
(`plans/d3d12-on-wine11.md`, the row `| D20 |`): the fault M1 and M2 found, written for Apple's D3DMetal /
Game Porting Toolkit team. You file it yourself in Feedback Assistant (the app, or feedbackassistant.apple.com),
with your own Apple account; nothing of it has been posted. Pick the area that fits a developer tool: something
like "Developer Tools" and then "Game Porting Toolkit". I could not read Feedback Assistant's menus from here, so
the exact wording is a guess. Attach nothing: every run log and debugger report of M1 and M2 holds a user name or
a home-folder path, and the report is written to stand on its own text. If Feedback Assistant offers to gather a
system diagnosis, that is a file from this Mac and your choice; the report does not need it. The repo's privacy
rules apply to anything you add: no user names, no home-folder paths, no Steam ids, no wrapper bundle ids, no
company or team names. Everything between the two lines below is the report (about 470 words); the title goes in
the title field.

---

**Title:** D3DMetal 3.0: dxgi.dll's start-up thread calls pthread_setname_np with %gs on the Windows TEB and faults on upstream Wine 10.5 and later

**Summary**

On upstream Wine 11.16, any process that loads D3DMetal 3.0's dxgi.dll faults during DllMain's start-up work, before anything is drawn: a read of address 0 inside pthread_setname_np. The thread that dxgi.dll creates enters libd3dshared.dylib directly from Windows code, while upstream Wine keeps %gs on the Windows TEB there.

**Environment**

- D3DMetal 3.0 (the framework's version string: PROJECT:D3DMetal-3.0), from Game Porting Toolkit 3.0
- x86_64 under Rosetta 2, macOS 27.3 (26C62), Apple silicon
- Host: upstream Wine 11.16. We infer the same for any upstream Wine from 10.5 on: commit 3a16aabbf55be5e0416c53b498ed1d085b8d410d (merge request 6866, merged 2025-04-02).

**Sequence (measured)**

1. dxgi.dll's DllMain (0x180001110) makes two __wine_unix_call calls into libd3dshared.dylib. Both work.
2. It then calls CreateThread on a small PE function (0x180001260) that calls the returned table's ThreadCallback (libd3dshared + 0x35b0) directly, through no Wine dispatcher.
3. ThreadCallback calls pthread_setname_np("D3DMetalWineThread") at libd3dshared + 0x3612 (return address + 0x3617).
4. pthread_setname_np loads %rbx from %gs:0, gets 0, and faults at pthread_setname_np + 51 (xorq (%rbx), %rax).

**Expected:** the thread is named and start-up goes on. **Actual:** an unhandled page fault on a read of address 0; the process ends.

**Why**

Read in Wine's source: since that commit, upstream Wine sets the GS base to the TEB while a thread runs PE code, and to the macOS thread record only inside its syscall and unix-call dispatchers and its signal handlers. We infer that this thread runs macOS code with %gs on the TEB, whose first 8 bytes are 0. We did not read the GS base at the fault.

**Scope**

We infer that every process that loads this dxgi.dll is affected. Measured: the same D3DMetal files run a D3D12 game on a Wine 10 based build on the same Mac. Read in source, not run: Wine 10.0 and CrossOver 26.3 do not swap %gs.

**A second, related dependency**

D3DMetal's PE DLLs import ntdll.__wine_unix_call. Upstream Wine's ntdll does not export it (11.16 reports a call to an unimplemented function), so we supplied it from a small helper DLL to get this far.

**Suggested directions**

- Enter macOS code from that thread through __wine_unix_call, as DllMain's first two calls do; or
- have libd3dshared's callbacks set the thread's macOS TSD / GS base on entry and put it back on return.

**Not known**

- Whether the D3DMetal 4.0 betas behave the same; we have not run one.
- The Rosetta 2 mode that merge request 6866's cover letter mentions, in which code in certain regions sees the TEB through %gs, and whether it bears on this.

This investigation was done with the help of an AI assistant; the offsets were read from the shipped binaries with otool, and the fault from lldb and winedbg.

---
