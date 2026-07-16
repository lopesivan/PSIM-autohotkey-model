#NoEnv
#SingleInstance, Force
SendMode, Input
SetTitleMatchMode, 2
SetWorkingDir, %A_ScriptDir%
SetKeyDelay, 10, 10

; ====================== CONFIG ======================
base    := "C:\Documents and Settings\Administrator\My Documents\Tina"
appPath := "C:\Program Files\DesignSoft\Tina 9 - TI\TINA.EXE"   ; ajuste se for outro prog
; ====================================================

; ==================== FUNÇÕES =======================
CreateExemploDir(base, ByRef nameOnly := "")
{
    if !FileExist(base)
        FileCreateDir, %base%      ; garante a pasta base

    n := 1
    Loop
    {
        name := (n < 10 ? "0" n : n) . "-exemplo"  ; 01-exemplo, 02-exemplo, ...
        dir  := base . "\" . name
        if !FileExist(dir)
        {
            FileCreateDir, %dir%
            if (ErrorLevel)
                return ""
            nameOnly := name
            return dir
        }
        n++
    }
}
; ====================================================

; 1) Cria a pasta numerada (01-exemplo, 02-exemplo, ...)
createdDir := CreateExemploDir(base, nameOnly)
if (createdDir = "")
{
    MsgBox, 16, Erro, Não foi possível criar a pasta em:`n%base%
    ExitApp
}

; 2) Abre o programa e foca a janela
Run, "%appPath%",, , pid
if (ErrorLevel) {
    MsgBox, 16, Erro, Falha ao abrir:`n%appPath%
    ExitApp
}
WinWait, ahk_pid %pid%,, 10
WinActivate, ahk_pid %pid%
WinWaitActive, ahk_pid %pid%,, 5
Sleep, 1500
;Sleep, 200

nome_arq := "cir"

; save
Send, !f      ; alt_f 
Send, {Down}
Send, {Down}
Send, {Down}
Send, {Down}
Send, {Enter}
SendInput, %createdDir%\%nome_arq%
Send, {Enter}

ExitApp









