# Section 1. Introduction

> **Obfuscation and Overcoming It** (*Обфускация и ее преодоление*) — Author: Kris Kaspersky (*Крис Касперски*, handle "Argentine Swamp Beaver / nezumi el raton / Fat Coypu / мыщъх"). Originally written in Russian (16-page PDF manuscript exported from OpenOffice.org Writer). Original text and figures remain the copyright of the author; this English translation is for personal study and cross-reference only, not for distribution.

> *"sorry guys — there was so much fuzz on all message boards about the new Elliptic Curves DSA in latest Armadillo — we just had to do it... Take it as proof of concept, that it is not enough to implement strong crypto, you also should understand it for implementing well... Shouts go out to all, who made this possible especially to clive for donating some CPU power :-)"*〔1〕 — TMG group

**A few years ago, when the cyberwars seemed to be over and hackers had cracked everything in sight, programmers unexpectedly deployed a powerful weapon—code obfuscation—originally invented by hackers themselves, and turned it against them. Adequate countermeasures do not exist to this day, but the first steps in this direction have already been taken!**

**Obfuscation** (from the English word *obfuscation* — literally *"confusing"* or *"bewildering"*) refers to the set of techniques and tools aimed at making program code difficult to analyze. Different types of obfuscators exist: some target interpreted languages such as Perl or PHP and "mangle" the source code (stripping comments, assigning meaningless names to variables, encrypting string constants, etc.), while others "grind up" the bytecode of Java and .NET virtual machines, which is technically much harder to do (Editor's note in manuscript: a link to the .NET article would be appropriate here). The most sophisticated obfuscators break directly into native machine code, "diluting" it with junk instructions (*мусорные инструкции*) and performing a whole series of structural (and, less commonly, mathematical) transformations that alter the program beyond recognition.

It is this latter class of "obfuscators" that we are going to discuss. In fact, they are the very same polymorphic generators (*полиморфные генераторы*) known since time immemorial, merely dressed up in a new buzzword—which does not change the essence of the matter. The problem is that a polymorphic generator can churn out a billion meaningless instructions in a matter of seconds, mixing them with just a few kilobytes of useful code—modern processors and hard drives allow this luxury, albeit with a performance penalty, though nobody has cared about efficiency for a long time now.

Disassemblers have not yet learned to strip out "junk" (*мусор*) automatically, and analyzing megabytes of code by hand with a "chisel" is unrealistic. What we need are advanced control-flow reconstruction (*реконструкция потока управления*) techniques that melt down "junk-ridden" code and separate it into "useful" and "useless" fractions—yet such techniques do not even exist at the level of "theoretical understanding." And although a few ideas along these lines do exist (for instance, overlaying a dynamic execution trace path onto data dependency graphs), practical implementation is still a long way off.

![Figure 1: NFO file from the cracking group TMG, who cracked the Armadillo obfuscator and openly released it on the eDonkey network](assets/ch01-introduction-fig-001.png)

Obfuscation techniques are actively used by advanced packers and protectors such as ***Armadillo*** (now renamed Software Passport, downloadable from the vendor's website at http://siliconrealms.com/armadillo.shtml), ***eXtreme Protector*** (developer website at http://www.oreans.com/xprotector/), and others. Most protectors "obfuscate" only their own unpacker stub (*распаковщик*), fearing to meddle with the protected application's own code because doing so is fraught with unexpected bugs cropping up in the most unpredictable places. What programmer would like that kind of protection? Nevertheless, obfuscating serial-number (or keyfile) verification routines is quite common. Typically, it is implemented in a semi-automatic mode where the protection author interacts with the obfuscator in one way or another (for example, by writing a script that the obfuscator translates into junk-filled machine code, acting like an "inefficient" compiler).

![Figure 2: Official website of the protector-obfuscator eXtreme Protector](assets/ch01-introduction-fig-002.png)

Obfuscation is a serious nuisance to hackers, impeding algorithm reconstruction and rapid protection cracking, yet these headaches pale in comparison to the predicament facing the anti-virus industry. To crack a program, analyzing its underlying algorithm is generally unnecessary. Discovering malicious code (*malware*), however, is impossible without doing so! Still, the worries of the "law enforcement officers" do not concern us—let them sweat over it themselves; after all, that is what they are paid for. We will focus exclusively on techniques for cracking "obfuscated" programs, which hackers are forced to confront more and more often.

![Figure 3: Attempting to crack a program protected by Armadillo triggers fierce complaints from the protection](assets/ch01-introduction-fig-003.png)

The techniques proposed here are aimed primarily at programs protected by a "trial period" (*испытательный срок*)—that is, for some period of time the program must run in full-featured mode without requiring a key (and the vast majority of shareware programs are distributed under precisely these terms). To some, this prerequisite might seem overly restrictive. What about feature-locked programs, or programs that refuse to launch at all without a key? Alas! In the general case, they are completely impossible to crack! If a programmer has encrypted part of the program with a strong cryptographic algorithm, then without knowing the key, a hacker simply cannot reach the locked functionality! True, if the hacker possesses at least a single valid key (say, several hackers chipped in to buy one copy of the program), the situation becomes much simpler—but in that case it is easier to distribute the key itself than to rummage through the bowels of obfuscated code. By the way, what specific tricks of the trade do obfuscators actually use?

> 〔1〕 Original footnote 1 on page 1 provides the author's Russian translation of the English TMG epigraph above.

# Section 2. How an Obfuscator Works

As doctors say, AIDS is not a death sentence. The same goes for obfuscation. Far from every obfuscator employs advanced "code-tangling" techniques, so there is no need to panic at the mere mention of the word.

In the simplest case, a polymorphic generator merely "pumps" the program full of meaningless instructions (*незначащие команды*) such as `nop`, `xchg reg,reg`, `or reg,reg`〔2〕; never-taken conditional branches such as `xor reg,reg`/`jnz junk`, where `xor` is a meaningful instruction and `junk` is "dead code" (*мертвый код*), and so on. Here is an example:

```
        or     ch, ch                 ; "мусор", не воздействующий на регистр ch,
                                      ; но воздействующий на регистр флагов, однако
                                      ; это воздействие перекрываются последующим xor
        xor    eax,eax                ; потенциально значимая команда
                                      ; (почему "потенциально" будет пояснено ниже)
        seto   bl                     ; "мусор", устанавливающий bl в 1, если есть
                                      ; переполнение, а после xor его всегда нет
        repne  jnz short loc_43409A   ; "мусор", передающий управление если не ноль,
                                      ; но после xor флаг нуля всегда установлен,
                                      ; плюс бессмысленный префикс repne
        rep    jnp short loc_43408D   ; "мусор", передающий управление если нечет
                                      ; но после xor флаг четности всегда установлен
        jo     short loc_434094       ; "мусор", передающий управление если флаг
                                      ; переполнения установлен, а он сброшен xor
        xchg   ebx,ebx                ; "мусор", обмен регистров ebx местами
```

*Listing 1: Code littered with junk by an obfuscator, containing only a single potentially meaningful instruction — `xor eax,eax`*

> **Code Comment Notes (translation of Russian comments in Listing 1)**:
> - `or ch, ch`: "junk" that does not affect register `ch`, though it modifies the flags register; however, that effect is overwritten by the subsequent `xor`.
> - `xor eax,eax`: **potentially meaningful instruction** (why "potentially" will be explained below).
> - `seto bl`: "junk" that sets `bl` to 1 if overflow occurred, but after `xor` overflow is always cleared.
> - `repne jnz short loc_43409A`: "junk" that branches if not zero, but after `xor` the Zero Flag (ZF) is always set, plus a meaningless `repne` prefix.
> - `rep jnp short loc_43408D`: "junk" that branches if parity is odd, but after `xor` the Parity Flag (PF) is always set.
> - `jo short loc_434094`: "junk" that branches if the Overflow Flag (OF) is set, but it was cleared by `xor`.
> - `xchg ebx,ebx`: "junk" swapping register `ebx` with itself.

A fairly straightforward script for IDA Pro can find all obviously meaningless instructions and either highlight them as "junk" or strip them out altogether. Long ago, Ilfak Guilfanov wrote **highlighter**—a plugin designed specifically for this purpose (see Figure 4) and distributed free of charge with source code at http://www.hexblog.com/ida_pro/files/highlighter.zip. However, its "free" nature comes with a catch: compiling the plugin requires the IDA SDK, and not just any version, but specifically the latest one. In other words, most IDA Pro users will not be able to compile it—but that is no reason to despair, because the exact same thing can be implemented on your own using IDA Pro's built-in scripting language (IDC) in literally half an hour (the language itself is described in detail in the book *The IDA Pro Way of Thinking* [*Образ мышления — IDA PRO*], whose electronic edition can be downloaded for free from my beaver server at ftp://nezumi.org.ru).

![Figure 4: Output of the highlighter plugin, which allows marking "junk" instructions with a "light-blue bar" (warning: the marking here is done manually! There is not even a hint of automation!)](assets/ch02-how-obfuscators-work-fig-001.png)

More sophisticated obfuscators "shuffle" the code, twisting the control flow into a tangled spiral of conditional and unconditional jumps that exploit the technique of **instruction overlapping** (*перекрытие команд*): certain bytes belong to two, and in some cases even three (!), machine instructions at once, which "blinds" disassemblers and forces them to generate an incomplete and erroneous listing!

![Figure 5: Control-flow visualization of an "obfuscated" program: linear code turns into an impenetrable forest where it is very easy to get lost](assets/ch02-how-obfuscators-work-fig-002.png)

Still, in interactive mode (praise be to IDA Pro) it is possible to disassemble such code, though it is terribly tedious. A much better approach is to use a **tracer** (*трассер*), which generates a trace listing of the machine instructions actually executed. At the same time, this gets rid of part of the junk and "dead" code. We will return to tracers later, but for now let us go back to disassemblers. Consider the following listing fragment generated by IDA Pro:

```
.adata:0043400E loc_43400E:                          ; CODE XREF: .adata:00434023j
.adata:0043400E                                      ; .adata:loc_43401Aj
.adata:0043400E               mov     eax, 0EBB907EBh
.adata:00434013
.adata:00434013 loc_434013:                          ; CODE XREF: .adata:loc_43401Dj
.adata:00434013               seto    bl             ; <-  прыжок в середину команды
.adata:00434016               or      ch, bh
.adata:00434018               jmp     short loc_434025
.adata:00434018
.adata:0043401A loc_43401A:                          ; CODE XREF: .adata:00434009j
.adata:0043401A               repne jmp short near ptr loc_43400E+4
.adata:0043401D
.adata:0043401D loc_43401D:                          ; CODE XREF: .adata:loc_43400Cj
.adata:0043401D               jmp     short near ptr loc_434013+2
```

*Listing 2: Demonstration of the machine instruction "overlapping" technique used by obfuscators*

> **Code Comment Notes**: The comment on `.adata:00434013 seto bl` reads `; <- jump into the middle of the instruction`.

Pay attention to the instruction `043401Dh:jmp short loc_434013+2` (highlighted in bold in the original), which jumps to address `434013h+2h == 434015h`—that is, right into the middle of the instruction `434013h:seto bl` (also highlighted in bold). Literally into the middle! From the viewpoint of a disassembler (even one as advanced as IDA Pro), an instruction is an "atomic" structural unit, meaning it is indivisible. In reality, however, every machine instruction is just a sequence of bytes and can be executed starting from any offset! At any rate, x86 processors do not require code alignment. In other words, we do not have "instructions"—we only have bytes! If we begin executing an instruction from a byte other than its first, we get a completely different instruction! Unfortunately, IDA Pro does not let us see which one directly. To follow the jump `043401Dh:jmp short loc_434013+2`, we must place the cursor on the label `loc_434013` and press `<U>` to "undefine" (crumble) the disassembled code back into raw bytes, then move to address `434015h` and press `<C>` to convert the bytes back into disassembled code, yielding the following result:

```
.adata:0043400E unk_43400E    db 0B8h ; ┐            ; CODE XREF: .adata:loc_434023j
.adata:0043400F               db 0EBh ; ы
.adata:00434010               db    7
.adata:00434011               db 0B9h ; │
.adata:00434012 loc_434012:                          ; CODE XREF: .adata:loc_43401Aj
.adata:00434012               jmp     short loc_434023
.adata:00434014
.adata:00434014               nop
.adata:00434015
.adata:00434015 loc_434015:                          ; CODE XREF: .adata:loc_43401Dj
.adata:00434015               jmp     short loc_43401F      ; <-  прыжок сюда
.adata:00434017
.adata:00434017               std
.adata:00434018               jmp     short loc_434025
.adata:0043401A
.adata:0043401A loc_43401A:                          ; CODE XREF: .adata:00434009j
.adata:0043401A               repne jmp short loc_434012
```

*Listing 3: "Unmasking" the overlapped instruction*

> **Code Comment Notes**: The comment on `.adata:00434015 jmp short loc_43401F` reads `; <- jump lands here`.

We see that in place of `seto bl`, a pair of instructions `jmp loc_43401F/std` has emerged. Which of the two listings is the right one? The first or the second? Taken individually—neither one. They become "correct" only when taken together! Yet keeping all these details in your head is impossible, and IDA Pro provides no way to switch rapidly between two alternative disassembly views. The only workaround is to paste the "alternative" listing into comments, which is feasible only when there are just two views. If the same machine instruction has three or more "entry points," comments no longer save you and total confusion ensues, forcing you to abandon the disassembler in favor of a tracer (compare the disassembler listing with the tracer log shown in Listing 8).

Clever obfuscators track **data dependencies** (*зависимости по данным*), injecting plausible-looking instructions with **zero net effect** (*инструкции с "нулевым эффектом"*). Let us illustrate this with a concrete example. Suppose the obfuscator encounters the following construct:

```
        PUSH EAX              ; <- последнее обращение к eax
        MOV EAX,EBX           ; <- реинициализация eax
```

*Listing 4: Original code prior to obfuscation*

> **Code Comment Notes**: `PUSH EAX` is `; <- last read of eax`; `MOV EAX,EBX` is `; <- reinitialization of eax`.

It is easy to show that between the last read of `eax` and its reinitialization, register `eax` can be modified in any way whatsoever without harming program execution, since any intermediate assignments will be overwritten by `mov eax,ebx` anyway. The "obfuscated" code might look like this, for example:

```
        push eax              ; <-  последнее значимое обращение к eax
        xor eax,eax           ; мусор
l1:
        inc eax               ; мусор
        jz     l2             ; мусор
        cmp    eax, ebx       ; мусор
        jnz    l1             ; мусор
        cmp    eax, ecx       ; мусор
        jge    l1             ; мусор
l2:
        sub eax, 666h         ; мусор
        shl eax, 1            ; мусор
        mov eax, ebx          ; <-  значимая реиницилизация eax
```

*Listing 5: Code after obfuscation*

> **Code Comment Notes**: `push eax` is `; <- last meaningful read of eax`; all intermediate `; мусор` lines mean `; junk`; `mov eax, ebx` is `; <- meaningful reinitialization of eax`.

Furthermore, obfuscators can temporarily save a register on the stack, "abuse" it to their heart's content, and then restore its original value:

```
001B:0043402C  50             PUSH    EAX            ; сохраняем eax
001B:0043402D  51             PUSH    ECX            ; сохраняем ecx
001B:0043402E  EB0F           JMP     0043403F
001B:0043403F  F2EBF5         REPNZ JMP 00434037
001B:00434037  EB0F           JMP     00434048
001B:00434048  EBE9           JMP     00434033
001B:00434033  B8EB07B9EB     MOV     EAX,EBB907EB   ; "гадим" в eax
001B:0043403B  08FD           OR      CH,BH          ; "гадим" в ch
001B:0043403D  EB0B           JMP     0043404A
001B:0043404A  F3EBE4         REPZ    JMP 00434031
001B:00434031  EB0F           JMP     00434042
001B:00434042  EBF6           JMP     0043403A
001B:0043403A  EB08           JMP     00434044
001B:00434044  F2EB08         REPNZ   JMP 0043404F
001B:0043404F  59             POP     ECX            ; восстанавливаем ecx
001B:00434050  58             POP     EAX            ; восстанавливаем eax
```

*Listing 6: Temporarily saving registers on the stack and subsequently restoring them (for clarity, a tracer log is shown here instead of disassembly text)*

> **Code Comment Notes**: `PUSH EAX / ECX` = `; save eax / ecx`; `MOV EAX,EBB907EB` and `OR CH,BH` = `; "clobber / trash" eax / ch`; `POP ECX / EAX` = `; restore ecx / eax`.

At first glance, the instruction `MOV EAX,EBB907EBh` looks "meaningful," but in reality it is pure "junk" neutralized by the surrounding `push eax/pop eax` pair; in essence, this entire conglomerate has zero net effect—it is code that accomplishes nothing at all. Consequently, conclusions about whether instructions are "meaningful" must be drawn with extreme caution: until a given piece of code is proven to produce an actual effect, it should be treated as "junk" by default.

Some obfuscators also love to inject **fake decryptors** (*подложные расшифровщики*) that decrypt and immediately re-encrypt arbitrary regions of memory (see Listing 7).

```
00434105   83ED 06            SUB EBP,6
00434108   B8 3B010000        MOV EAX,13B
0043410D   03C5               ADD EAX,EBP
0043410F   33DB               XOR EBX,EBX
00434111   81C3 01010101      ADD EBX,1010101
00434117   3118               XOR DWORD PTR DS:[EAX],EBX    ; <- расшифровываем
00434119   8138 78540000      CMP DWORD PTR DS:[EAX],5478
0043411F   74 04              JE SHORT app_test.00434125
00434121   3118               XOR DWORD PTR DS:[EAX],EBX    ; <- зашифровываем
00434123  ^EB EC              JMP SHORT app_test.00434111
```

*Listing 7: A "fake" decryptor loop injected by an obfuscator*

> **Code Comment Notes**: `00434117` comment is `; <- decrypt`; `00434121` comment is `; <- re-encrypt`.

Naturally, all these operations introduce side effects (at the very least, modifying CPU flags), forcing the obfuscator to perform numerous additional checks to ensure that these side effects do not fatally corrupt the protected program. Developing a high-quality, reliable obfuscator is a challenging engineering task, but the time invested pays off. The uselessness of "zero-effect instructions" can no longer be spotted visually, and an ordinary control-flow tracer is of no help here. One must trace not only control flow, but also **data flow** (*поток данных*)—that is, track the actual changes to register and memory values. Typically, graphs are used for this purpose, and the team led by the legendary Volodya from the equally legendary wasm.ru has come very close to solving this problem. It is not all that complicated: as soon as a dependency graph closes back on itself, all "redundant" operations on the data are eliminated, leaving only the essence.

The **LOCO** analyzer (see Figure 6), created by a trio of wizards named Matias Madou, Ludo Van Put, and Koen De Bosschere, is virtually the only publicly available tool of its kind. Unfortunately, it is unsuitable for practical cracking work and resembles more of a research toy—albeit one well worth tinkering with. Its source code (along with documentation and a wealth of interesting papers on [de]obfuscation) can be downloaded for free from the official Diablo website (http://www.elis.ugent.be/diablo/?q=obfuscation); however, it runs only under UNIX. Windows hackers are left out in the cold.

![Figure 6: User interface of the LOCO analyzer](assets/ch02-how-obfuscators-work-fig-003.png)

The most perverse (pardon me, the most advanced) obfuscators perform **mathematical transformations** on program code, and that is where things get truly grim. Specifically, an instruction like `a++` can be replaced by the equivalent construct `a += (sin(x)² + cos(x)²)`, where `sin/cos` are computed "by hand" using the dumbest, most unwieldy series expansion imaginable—one in which not even an academician could recognize the original trigonometric identity.

Classical data tracers are helpless against such transformations, because in this case the data dependency graph does not close back on itself and the redundancy introduced by the obfuscator is never cancelled out! Nevertheless, in interactive mode something can still be done. Look: at the input we have a variable `a` which, after long and mysterious manipulations, is incremented by one. Provided the code is linear and invariant with respect to other data (meaning it does not depend on them), a hacker can boldly replace the entire contraption with `a++`. The key requirement is that the analysis tool provide a convenient, visual, and consistent way to visualize data flow. No such tools exist yet, making this a challenge for the future! (Well? Anyone's hands itching? Who is complaining that there is nothing left to sink their teeth into, no problem worthy of their intellect? Go for it!)

> 〔2〕 Instructions of the `OR REG,REG` "family" (`TEST REG,REG`, `ADD REG,0`) modify the flags register and therefore by no means belong to the category of "completely no-op" instructions.

# Section 3. How to Break It

To experience all the delights of obfuscation firsthand, just grab *Armadillo*, pack your own `"hello, world!"` program with it, and then poke at it with a debugger or disassembler. Good grief! It is enough to drive you out of your mind! No matter how long you trace the program, you cannot see a shred of meaning! We are surrounded by pitch darkness, the impenetrable gloom of a wild jungle of tangled code. Could anyone possibly crack this? Believe me, guys, it is possible!

![Figure 7: Attempting to crack Armadillo in Hiew strikes terror even into seasoned hackers—the code looks like utter gibberish, which in essence it is](assets/ch03-how-to-break-it-fig-001.png)

Let us start with the fact that you can almost always take a memory dump (*дамп*) from a running program, no matter how fiercely the unpacker resists. Techniques for defeating unpackers are quite diverse and deserve a dedicated article; since our topic is obfuscation, we will stay focused. Let us merely mention the **CopyMem II** dynamic decryption mechanism used by *Armadillo*, in which memory is decrypted page by page: *Armadillo* intercepts access to an encrypted page via the `NO_ACCESS` page attribute and Structured Exception Handling (SEH), decrypts the page, and subsequently re-encrypts it. Even so, it is entirely feasible to write a kernel driver that monitors exceptions and dumps each page the moment its decryption completes. Analyzing the protector's "obfuscated" code is completely unnecessary for this—though things are not always so rosy…

## 3.1 Deobfuscating the Code

No matter how hard a hacker tries to avoid analyzing obfuscated code, sooner or later they will stumble into a situation where full algorithm reconstruction is genuinely indispensable! A battle with the obfuscator is inevitable! And since that is the case, we need to prepare ourselves in advance. Let us see what aces we have up our sleeves and how we can counter it.

First, let us write a **tracer** (*трассер*). Frankly, you will have to write one sooner or later anyway, if only to understand how a debugger works under the hood. Better yet, make it a "thermonuclear" tracer running in Ring 0 (kernel mode) so that it bypasses the anti-debugging tricks that obfuscators love so dearly.

An execution trace log of the program already familiar to us from Listing 2 will look like this (if you are too lazy to write your own tracer, you can use SoftICE: simply close the code window with the `WC` command so that the output of single-stepping with the `T` command dumps straight into the lower history window, from which you can extract it by saving the command history in Symbol Loader via `File -> Save Soft-Ice History As`):

```
001B:00434001  E800000000             CALL   00434006
001B:00434006  5D                     POP    EBP
001B:00434007  50                     PUSH   EAX
001B:00434008  51                     PUSH   ECX
001B:00434009  EB0F                   JMP    0043401A               (JUMP ↓)
001B:0043401A  F2EBF5                 REPNZ  JMP 00434012           (JUMP ↑)
001B:00434012* EB0F                   JMP    00434023               (JUMP ↓)
001B:00434023  EBE9                   JMP    0043400E               (JUMP ↑)
001B:0043400E  B8EB07B9EB             MOV    EAX,EBB907EB
001B:00434013* 0F90EB                 SETO   BL
001B:00434016* 08FD                   OR     CH,BH
001B:00434018  EB0B                   JMP    00434025               (JUMP ↓)
001B:00434025  F3EBE4                 REPZ   JMP  0043400C          (JUMP ↑)
001B:0043400C  EB0F                   JMP    0043401D               (JUMP ↓)
001B:0043401D  EBF6                   JMP    00434015               (JUMP ↑)
001B:00434015  EB08                   JMP    0043401F               (JUMP ↓)
001B:0043401F  F2EB08                 REPNZ  JMP 0043402A           (JUMP ↓)
001B:0043402A  59                     POP    ECX
001B:0043402B  58                     POP    EAX
001B:0043402C  50                     PUSH   EAX
001B:0043402D  51                     PUSH   ECX
001B:0043402E  EB0F                   JMP    0043403F               (JUMP ↓)
001B:0043403F  F2EBF5                 REPNZ  JMP 00434037           (JUMP ↑)
001B:00434037  EB0F                   JMP    00434048               (JUMP ↓)
001B:00434048  EBE9                   JMP    00434033               (JUMP ↑)
001B:00434033  B8EB07B9EB             MOV    EAX,EBB907EB
001B:00434038  0F90EB                 SETO   BL
001B:0043403B  08FD                   OR     CH,BH
001B:0043403D  EB0B                   JMP    0043404A               (JUMP ↓)
001B:0043404A  F3EBE4                 REPZ   JMP  00434031          (JUMP ↑)
001B:00434031  EB0F                   JMP    00434042               (JUMP ↓)
001B:00434042  EBF6                   JMP    0043403A               (JUMP ↑)
001B:0043403A  EB08                   JMP    00434044               (JUMP ↓)
001B:00434044  F2EB08                 REPNZ  JMP 0043404F           (JUMP ↓)
001B:0043404F  59                     POP    ECX
001B:00434050  58                     POP    EAX
```

*Listing 8: Tracer execution log*

Much clearer than the disassembler listing, isn't it? Now there is no need to hop around conditional jumps guessing which ones are taken and which are not; moreover, the problem of overlapping machine instructions vanishes naturally. Notice the addresses `434012h`, `00434013h`, and `00434016h` (and `00434015` below). Aha! Those are our "overlapped" instructions! What the disassembler struggled so mightily to show us, the tracer hands us for free! This is the program's actual execution flow—still full of junk, to be sure, but at least free of the hidden instructions we had to wrestle with in the disassembler.

The resulting trace log can (and should!) be piped through various filter programs (*программы-фильтры*, which you will also have to write yourself) that recognize and strip out junk instructions. That said, you can also perform this cleanup by hand by loading the trace log into any text editor (such as the one built into FAR Manager). After a few minutes of editing, we obtain the following genuinely meaningful core code:

```
001B:00434001  E800000000     CALL    00434006
001B:00434006  5D             POP     EBP
001B:00434077  33C9           XOR     ECX,ECX
001B:004340C3  33C0           XOR     EAX,EAX
001B:004340D3  8B0424         MOV     EAX,[ESP]
001B:004340DB  C60090         MOV     BYTE PTR [EAX],90
001B:00434105  83ED06         SUB     EBP,06
```

*Listing 9: Trace listing "cleaned up" by hand*

The biggest headache comes from **loops** (*циклы*). A tracer unrolls them into a multi-kilometer stretch of endlessly repeating code. You will wear your fingers out scrolling through it! Thus, we cannot do without a filter that detects and "collapses" repeating constructs.

A great idea is to **feed the tracer log through an optimizing compiler** (*оптимизирующий компилятор*), which uses graph algorithms to eliminate redundant assignments (**Warning**: *you must feed the dynamic tracer log, NOT the static disassembler listing, because the latter is inaccurate, incomplete, and utterly useless!*). Naturally, it will not be able to recognize mathematical identities like `sin(x)²+cos(x)²`, but it will throw out the vast majority of "zero-effect instructions" without our having to implement graph algorithms ourselves or reinvent wheels written long before us. Besides, we could never outperform the authors of optimizing compilers anyway—though there is one caveat here. Compilers are extremely conservative when optimizing memory accesses, so "fake" decryptors like the one in Listing 7 will not be optimized away by the compiler despite their obvious "zero net effect." Either we must handle that part of the cleanup ourselves, or… simply live with the fact that not all junk has been scrubbed from the listing. (After all, we do not need a "perfect" listing, do we? We will work with what we get.)

The best foundation to build upon is the **gcc** compiler, since its source code is open. Obviously, you cannot just feed a raw tracer log straight into gcc to "optimize" it, because the log is "written" in assembly language! We have two paths: write a relatively simple translator that converts the assembly tracer log into a C program (which can then be optimized by any C compiler, not just gcc), or—better yet—translate the tracer log directly into gcc's **intermediate representation** (RTL/GIMPLE, documented in the gcc internals manual) and pass it through the GNU optimizer. With the latter approach, we gain the ability to pass the optimizer additional structural information about the program captured by our tracer, boosting the effectiveness of code cleanup even further. In short, our tracer (and filter programs) will work in tandem with the compiler's optimizer.

From there, it is only a short step to a full-fledged meta-decompiler (*мета-декомпилятор*), especially since active research in this direction is underway not only in hacker circles, but in academia as well. Analyzing "obfuscated" code is therefore not such an insurmountable task after all.

By the way, procedures processed by an obfuscator stand out sharply from all other functions and can be located via a simple statistical analysis of machine instruction frequency percentages. In "obfuscated" procedures, the instruction distribution will be highly anomalous. Moreover, such procedures are typically obscenely long. Logically, if someone went to the trouble of obfuscating a procedure's code, they did so for a reason! A protection mechanism is clearly hiding in there—a serial-number check or something of that sort. In this respect, obfuscation actually plays right into the hacker's hands!

## 3.2 Malevich's Black Square (Black-Box Analysis)

Various methods exist for analyzing the operating algorithms of devices whose internal "schematics" are unavailable. An "obfuscated" program can likewise be treated as a **black box** (*черный ящик*) with inputs and outputs, abstracting away from machine code and performing analysis at a much higher level.

**API function calls** (together with their arguments and return values) carry a tremendous amount of information; and if a hacker also manages to intercept standard library and runtime library (RTL) functions, the big picture of what is happening becomes largely clear. At the very least, the hacker can figure out what system characteristics the protection "binds" to and how it detects that the trial period has expired. And for cracking purposes, nothing more is usually needed! Instead of analyzing the program's own internal code, the hacker investigates how it interacts with the "outside world"—that is, with the operating system (OS)! The protection's "inner world" can then be completely ignored. Granted, this does not work on every program, but a great many are cracked in precisely this way!

```
Art.exe|0FF6D4E|GetProcAddress(77F80000,01049A04:"NtContinue") returns: 77F92796
Art.exe|0FF6D4E|GetProcAddress(77F80000,01049A3C:"NtRaiseException") returns: 77F860F2
Art.exe|0FF6D4E|GetProcAddress(77F80000,01049A7C:"KiUserExceptionDispatcher")returns;
Art.exe|0FF6D4E|GetProcAddress(77F80000,01049AC4:"NtQuerySystemInformation") returns;
Art.exe|0FF6D4E|GetProcAddress(77F80000,01049B0C:"NtAllocateVirtualMemory") returns;
Art.exe|0FF6D4E|GetProcAddress(77F80000,01049B50:"NtFreeVirtualMemory") returns;
Art.exe|0FF6D4E|GetProcAddress(77F80000,01049B90:"NtMapViewOfSection") returns;
Art.exe|0FEE7C2|VirtualAlloc(00000000,0000027D,00001000,00000040) returns: 01220000
Art.exe|10000AE|GetModuleFileNameA(00400000, 0012FE61, 000000FF) returns: 0000003B
Art.exe|0FFDA16|CreateFileA(0012FE61:"C:\bin\ElcomSoft\AdvancedRegistryTrace...",,,,)
Art.exe|0FFDBC3|CreateFileMappingA(9Ch,00h,02h,00h,00h,00h) returns: 000000A0
Art.exe|0FFDBD3|CloseHandle(0000009C) returns: 00000001
Art.exe|0FFDBF8|MapViewOfFile(A0h, 04h, 00h, 00h, 00h) returns: 01230000
Art.exe|0FE4EDD|GetActiveWindow() returns: 00000000
Art.exe|0FD5D98|MessageBoxA(0,499DC:"Debugger detected.",,"Protection Error") returns;
Art.exe|FFFFFFF|ExitProcess(72542079)
```

*Listing 10: Spying on API functions yields a wealth of information*

A major blunder committed by most obfuscators is that while "obfuscating" the code, they forget to "obfuscate" the **data structures** (at most, they merely encrypt them at rest). This allows classic cracking techniques such as "direct memory search for registration data" to work unabated. The hacker enters an arbitrary serial number, locates it in memory with a debugger, sets a memory breakpoint (*точка останова*), surfaces right inside the "obfuscated" verification routine, and inspects the situation. In half the cases, after a long series of contortions, the obfuscated routine simply returns `TRUE/FALSE` (in which case the hacker just flips the conditional jump); in the other half, the protection generates a "reference" (valid) serial number in memory that is easily spotted by visually inspecting the memory dump (in which case the hacker simply enters the snooped serial number into the program). More sophisticated verification schemes are exceedingly rare, and even then a valid serial can often be generated by the protection's own "hands" if it follows the pattern `if (func_generate_reg_num(user_name) == entered_reg_num) all_ok() else fuck_off();` As is easy to guess, the hacker locates `func_generate_reg_num` (finding it when the memory breakpoint on `user_name` triggers) and "peeks" at its return value. This technique is completely "transparent" and pierces right through any external packer/protector wrapper, once again confirming the well-known maxim that properly protecting a program is no walk in the park!

![Figure 8: Cracking a program using memory breakpoints and the memory window in SoftICE](assets/ch03-how-to-break-it-fig-002.png)

In "tough" cases, **data monitoring**—that is, watching the memory dump—comes to the rescue. The hacker fires up a tracer and stares at the `memory` window, analyzing how variables change over time. **Variables are the key to everything.** They make it possible to reconstruct an algorithm even without knowing the code; more precisely, there exist techniques for reconstructing code logic from the pattern of variable mutations. At present, these techniques are not yet fully mature and are virtually undocumented in public literature, but lively discussions are already underway in hacker backchannels. It is a promising direction well worth digging into.

![Figure 9: The LOCO utility tracking variable values](assets/ch03-how-to-break-it-fig-003.png)

## 3.3 Dungeons of the Virtual Machine

Returning to trial protections, recall that we have a program that launches at least once—and where it launches once, it can launch twice. Use your head a bit, and you can create conditions that allow the program to run an unlimited number of times. Roughly speaking, we place the program "under a bell jar" and feed it whatever environmental data it needs to keep running.

It is well known that virtual machines such as VMware "automatically" defeat trial protections. If a program maintains a run counter or records its installation date somewhere on the computer, once the trial expires you simply reinstall it onto a "clean" virtual machine snapshot and it continues working as if nothing happened. If the trial expiration date is hardcoded inside the program, the virtual machine's clock is rolled "back" and the protection never even suspects how ruthlessly it has been fooled. If the program "phones home" to the Internet to verify its license, the virtual machine is simply disconnected from the network. In short, virtual machines are great, except that they are… slow, inconvenient, and bulky.

```
app.exe|QueryValue|HKLM\Software\Licenses\{I5F218E3F24063708}|SUCCESS|0500000
app.exe|CreateKey |HKLM\Software\Licenses                    |SUCCESS|Key: 0xE132BB80
app.exe|SetValue  |HKLM\Software\Licenses\{I5F218E3F24063708}|SUCCESS|06000000
app.exe|CreateKey |HKLM\Software\Licenses                    |SUCCESS|Key: 0xE132BB80
app.exe|SetValue  |HKLM\Software\Licenses\{05F218E3F24063708}|SUCCESS|563EA80E0BA2A7A6
```

*Listing 11: A virtual registry and its monitoring log*

We can do this much more simply: it suffices to hook (*перехватить*) the core API functions responsible for system time, the file system, networking, and the registry—not forgetting `DeviceIoControl` and similar functions. That way, we can build a "lightweight" and very fast virtual machine (sandbox) that feeds the protection its own isolated file system and virtual registry. Incidentally, some protectors love to "litter" the system registry, so walling them up inside the dungeons of a virtual machine is only poetic justice.

Of course, this approach will not work against protections that, say, run for 30 minutes and then demand a restart, because there are countless ways to measure 30 minutes without calling any system APIs at all. A virtual machine is likewise powerless against annoying NAG screens or banners displayed by the free version of a program—but nobody claimed this method was a universal panacea. If a program can be defeated this way—great; if not—we use other avenues, attacking it according to one of the scenarios described earlier.

# Section 4. Conclusion

Strictly speaking, this article has not really been about obfuscation itself, but rather about techniques for cracking "obfuscated" programs—which is by no means the same thing. The future of obfuscation holds rather bleak prospects for hackers. Right off the top of my head, one can name translators that compile C code into bytecode for Turing Machines, Peirce's arrows (NOR gates), Petri nets (*Сети Петри*), and many other primitive abstract machines. The performance of modern processors already makes this practical. In practical terms, this spells total darkness for standard static code analysis methods. While scrubbing out junk instructions and eliminating redundancy injected by conventional "obfuscators" is theoretically possible (albeit extremely difficult in practice), "unscrambling" Petri-net bytecode is *flatly* impossible! It is a one-way process that nobody could reverse by 180 degrees. Writing a bytecode analyzer that raises the level of abstraction is certainly possible, yet even at that higher level it will take a very long time to figure out what is going where and how.

"Black-box" analysis holds far greater promise, as does building a virtual machine (sandbox) that cuts the protection off from the outside world. Disassemblers have **already** stalled in their evolution and will soon go extinct like mammoths. Recent versions of IDA Pro have introduced nothing radically new; worse still, signs of obvious degradation have set in, turning the disassembler's main window into… I do not even know how to describe "it" in polite company. Judge for yourselves (http://www.datarescue.com/idabase/5preview/index.htm, see Figure 10).

![Figure 10: The default primary mode of operation in IDA Pro 5.x (control-flow graph view)](assets/ch04-conclusion-fig-001.png)

As Yuri Haron (*Юрий Харон*) put it, *"I get the feeling that Ilfak has been zombified :)"*—and I (мыщъх) completely agree with him. Only Ilfak does not listen to this opinion and is preoccupied above all with boosting sales volume so that IDA Pro will be bought even by people who know nothing whatsoever about hacking or disassembling, and who instead of a genuinely working *tool* want to see a pretty graphical representation of a program's control flow that they can hang on the wall or show off to management. F-Secure is up to the exact same thing, scaring users with flashy "pin-up style" 3D renderings (http://www.f-secure.com/weblog/archives/archive-092005.html, see Figure 11).

![Figure 11: Three-dimensional graphical representation of the structure of the W32.Bagle worm—impressive, to be sure, but good only for Hollywood schlock, and certainly not for real-world analysis](assets/ch04-conclusion-fig-002.png)

One has to ask—what on earth is such a pretty 3D "representation" actually good for? What does it **really** show? On the other hand, "low-level" disassembling at the assembly-instruction level is not of much use anymore either. Modern programs have grown too bloated; the number of abstraction layers is measured in the dozens, and the "density" of meaningful code is inexorably approaching zero. A hundred-megabyte program implements a trivial algorithm that in the old days would have fit comfortably into a few kilobytes. Who even needs obfuscators at that point…

Hence the numerous attempts to visualize program execution flow, lifting us up to the level of analyzing code *structure* while descending to machine instructions only where truly necessary. Sadly, this methodology works much worse in practice than it looks on paper and only complicates analysis. The classic text disassembly mode we are all accustomed to is still present in IDA Pro (at least for now), but it is no longer the default mode. What a dismal trend…
