; ========================================================================
; Script AutoHotkey para automação do PSIM com Git
; ========================================================================
; Funcionalidade:
;   1. Cria uma pasta numerada (01-exemplo, 02-exemplo, etc.)
;   2. Abre o PSIM e salva um novo projeto na pasta criada
;   3. Copia o arquivo make-git.sh do template
;   4. Inicializa um repositório Git e faz o primeiro commit
; ========================================================================

#NoEnv                      ; Evita verificar variáveis vazias como variáveis de ambiente
#SingleInstance, Force      ; Permite apenas uma instância do script rodando
SendMode, Input             ; Usa o modo de envio mais rápido e confiável
SetTitleMatchMode, 2        ; Título da janela pode estar em qualquer posição
SetControlDelay, -1         ; Remove delay entre comandos de controle
SetKeyDelay, 10, 10         ; Define delay entre pressionamentos de tecla (10ms press, 10ms release)
SetWinDelay, 50             ; Define delay após operações de janela (50ms)
SetWorkingDir, %A_ScriptDir% ; Define o diretório de trabalho como o do script

; =================== CONFIGURAÇÃO ===================
; Diretório base onde os projetos serão criados
baseDir   := "C:\Documents and Settings\Administrator\My Documents\PSIM"

; Caminho do executável do PSIM
psimExe   := "C:\Program Files\PSIM9.1.4_softkey\PSIM.exe" ; <-- AJUSTE AQUI

; Nome do arquivo do projeto a ser salvo
saveName  := "projeto"   ; nome do arquivo a salvar
; ====================================================

; ========================================================================
; PASSO 1: CRIAR PASTA NUMERADA
; ========================================================================
; Cria uma pasta com nome sequencial (01-exemplo, 02-exemplo, etc.)
; e retorna o caminho completo da pasta criada
createdDir := CreateExemploDir(baseDir, nameOnly)

; Verifica se a pasta foi criada com sucesso
if (!createdDir) {
    MsgBox, 16, Erro, Falha ao criar pasta em:`n%baseDir%
    ExitApp
}

; ========================================================================
; PASSO 2: ABRIR O PSIM E CAPTURAR O PID DO PROCESSO
; ========================================================================
; Executa o PSIM e captura o Process ID (PID) para controle posterior
Run, "%psimExe%",, , psimPID

; Verifica se houve erro ao abrir o PSIM
if (ErrorLevel or !psimPID) {
    MsgBox, 16, Erro, Não consegui abrir o Psim:`n%psimExe%
    ExitApp
}

; Aguarda até 10 segundos para a janela do PSIM aparecer
if !WinWait("ahk_pid " . psimPID, "", 10000) {
    MsgBox, 16, Erro, Janela do Psim não apareceu (PID %psimPID%).
    ExitApp
}

; Ativa a janela do PSIM
WinActivate, ahk_pid %psimPID%

; Aguarda até 5 segundos para a janela ficar ativa
WinWaitActive, ahk_pid %psimPID%,, 5

; Aguarda 1.5 segundos para garantir que o PSIM carregou completamente
;Sleep, 1500
Sleep, 200

; Espera até 3s por esse popup e confirma (rodar onde quiser)
WinWait, ahk_class #32770, The pipe is being closed., 3
if (ErrorLevel = 0) {
    ControlClick, Button1
    ControlSend,, {Enter}
}

; ========================================================================
; PASSO 3: SALVAR PROJETO NO PSIM
; ========================================================================

Sleep, 1500
; Monta o caminho completo do arquivo a ser salvo
fullFile := createdDir . "\" . saveName

; Sequência de teclas para salvar o projeto:
Send, ^n      ; Ctrl+N - Novo projeto
Send, !f      ; Alt+F - Menu File
Send, {Down}  ; Navega no menu
Send, {Down}
Send, {Down}
Send, {Down}
Send, {Enter} ; Confirma opção "Save As"
SendInput, %fullFile%  ; Digita o caminho completo do arquivo
Send, {Enter} ; Confirma o salvamento

; Aguarda 1.5 segundos para o salvamento completar
Sleep, 1500

; ========================================================================
; PASSO 4: COPIAR ARQUIVO TEMPLATE (make-git.sh)
; ========================================================================
; Define os caminhos de origem e destino
srcDir  := baseDir . "\template\psim 9.1.4"  ; Pasta template
dstDir  := createdDir                      ; Pasta do projeto criado
srcFile := srcDir . "\make-git.sh"         ; Arquivo de origem
dstFile := dstDir . "\make-git.sh"         ; Arquivo de destino

; Verifica se o arquivo de origem existe
if !FileExist(srcFile) {
    MsgBox, 16, Erro, Arquivo não encontrado:`n%srcFile%
    ExitApp
}

; Garante que o diretório de destino existe
FileCreateDir, %dstDir%

; Copia o arquivo (flag 1 = sobrescrever se existir)
FileCopy, %srcFile%, %dstFile%, 1

; Verifica se houve erro na cópia
if (ErrorLevel)
    MsgBox, 16, Erro, Falha ao copiar para:`n%dstFile%
;else
;    MsgBox, 64, Sucesso, Copiado:`n%srcFile%`n→`n%dstFile%

; ========================================================================
; PASSO 5: CRIAR REPOSITÓRIO GIT VIA GIT BASH (NÃO-INTERATIVO)
; ========================================================================
; Configuração do Git Bash
msysBat  := "C:\Program Files\Git\git-bash.exe"  ; Caminho do Git Bash
destWin  := ""   ; Será preenchido com "ahk_pid NNN"

; Abre o Git Bash e captura o PID do lançador
Run, "%msysBat%",, , pidLauncher

; Verifica se houve erro ao abrir o Git Bash
if (ErrorLevel) {
    MsgBox, 16, Erro, Falha ao abrir:`n%msysBat%
    ExitApp
}

; ========================================================================
; PASSO 6: DESCOBRIR A JANELA REAL DO TERMINAL
; ========================================================================
; O Git Bash pode usar mintty ou conhost, então precisamos encontrar
; o PID correto da janela do terminal (não apenas do launcher)
termPID := WaitForGitBashWindow(pidLauncher, 10000)   ; timeout 10s

; Verifica se encontrou a janela do terminal
if (!termPID) {
    MsgBox, 16, Erro, Não encontrei a janela do Git Bash / mintty.
    ExitApp
}

; Define a janela de destino usando o PID do terminal
destWin := "ahk_pid " . termPID

; Ativa a janela do Git Bash (opcional)
WinActivate, %destWin%
WinWaitActive, %destWin%,, 3

; ========================================================================
; PASSO 7: EXECUTAR COMANDOS GIT NO TERMINAL
; ========================================================================
; Envia comandos para o terminal usando o PID
; {Text} preserva espaços e caracteres especiais

; Comando de teste para verificar se o terminal está pronto
SendLineToPID(termPID, "echo READY")

; Verifica a versão do Git instalada
SendLineToPID(termPID, "git --version")

; Navega para o diretório do projeto criado
; Converte o caminho Windows (C:\...) para formato MSYS (/c/...)
workDir := "cd '" . ToMSYSPath(createdDir) . "'"   ; mesma construção, agora entre aspas simples
SendLineToPID(termPID, workDir)

; Mostra o diretório atual (para verificação)
SendLineToPID(termPID, "pwd")

; Inicializa o repositório Git
SendLineToPID(termPID, "git init")

; Adiciona todos os arquivos ao staging
SendLineToPID(termPID, "git add .")

; Faz o commit inicial com mensagem "wip" (work in progress)
SendLineToPID(termPID, "git commit -m wip")

; Fecha o terminal Git Bash (se quiser)
SendLineToPID(termPID, "exit")

; ========================================================================
; FINALIZAÇÃO
; ========================================================================
; Mostra notificação de sucesso na bandeja do sistema
TrayTip, Tudo pronto ✅, Pasta: %nameOnly%`nArquivo: %saveName%, 4000

; Encerra o script
ExitApp


; ========================================================================
; ========================================================================
; FUNÇÕES AUXILIARES
; ========================================================================
; ========================================================================

; ========================================================================
; Função: WaitForGitBashWindow
; ========================================================================
; Descrição:
;   Aguarda até que a janela do terminal Git Bash apareça e retorna
;   o PID correto do processo do terminal (mintty, git-bash.exe ou console)
;
; Parâmetros:
;   launcherPID - PID do processo lançador do Git Bash
;   timeoutMs   - Tempo máximo de espera em milissegundos (padrão: 10000)
;
; Retorno:
;   PID do terminal se encontrado, 0 se timeout
; ========================================================================
WaitForGitBashWindow(launcherPID, timeoutMs := 10000) {
    start := A_TickCount  ; Marca o tempo inicial

    ; Caso raro: o próprio lançador tenha janela
    if WinExist("ahk_pid " . launcherPID)
        return launcherPID

    ; Loop de busca com timeout
    loop {
        ; Verifica se o tempo limite foi excedido
        if (A_TickCount - start > timeoutMs)
            return 0

        ; Preferir mintty (Git Bash padrão)
        if WinExist("ahk_exe mintty.exe") {
            ; Pega a janela mais "recente" do mintty (a ativa ou a primeira encontrada)
            WinGet, pidMint, PID, ahk_exe mintty.exe
            if (pidMint)
                return pidMint
        }

        ; Fallback: algumas instalações mostram janela do próprio git-bash.exe
        if WinExist("ahk_exe git-bash.exe") {
            WinGet, pidGB, PID, ahk_exe git-bash.exe
            if (pidGB)
                return pidGB
        }

        ; Fallback adicional: console clássico do Windows
        if WinExist("ahk_class ConsoleWindowClass") {
            WinGet, pidCon, PID, ahk_class ConsoleWindowClass
            if (pidCon)
                return pidCon
        }

        Sleep, 100  ; Aguarda 100ms antes de tentar novamente
    }
}

; ========================================================================
; Função: SendLineToPID
; ========================================================================
; Descrição:
;   Envia uma linha de texto (preservando espaços e caracteres especiais)
;   seguida de Enter para um processo específico via PID
;
; Parâmetros:
;   pid  - Process ID da janela alvo
;   text - Texto a ser enviado
;
; Notas:
;   - Usa {Text} para evitar que espaços/sinais sejam interpretados como teclas
;   - Aguarda 50ms após enviar para garantir processamento
; ========================================================================
SendLineToPID(pid, text) {
    win := "ahk_pid " . pid  ; Monta o identificador da janela
    ; {Text} evita que espaços/sinais sejam interpretados como teclas
    ControlSend,, {Text}%text%, %win%
    ControlSend,, {Enter}, %win%
    Sleep, 50  ; Aguarda 50ms para garantir que o comando foi processado
}

; ========================================================================
; Função: CreateExemploDir
; ========================================================================
; Descrição:
;   Cria um diretório com nome sequencial (01-exemplo, 02-exemplo, etc.)
;   no diretório base especificado
;
; Parâmetros:
;   base     - Caminho do diretório base
;   nameOnly - (ByRef) Retorna apenas o nome da pasta criada (ex: "01-exemplo")
;
; Retorno:
;   Caminho completo do diretório criado, ou string vazia se falhar
;
; Comportamento:
;   - Cria o diretório base se não existir
;   - Procura o próximo número disponível (01, 02, 03, ...)
;   - Adiciona zero à esquerda para números menores que 10
; ========================================================================
CreateExemploDir(base, ByRef nameOnly := "") {
    ; Cria o diretório base se não existir
    if !FileExist(base)
        FileCreateDir, %base%
    
    n := 1  ; Inicia contador de pastas
    
    ; Loop infinito até encontrar um número disponível
    Loop {
        ; Formata o nome: "01-exemplo", "02-exemplo", etc.
        name := (n < 10 ? "0" n : n) . "-exemplo"
        dir  := base . "\" . name
        
        ; Se o diretório não existir, cria
        if !FileExist(dir) {
            FileCreateDir, %dir%
            
            ; Verifica se houve erro na criação
            if (ErrorLevel)
                return ""
            
            ; Retorna apenas o nome da pasta (sem o caminho completo)
            nameOnly := name
            return dir
        }
        
        n++  ; Incrementa para testar o próximo número
    }
}

; ========================================================================
; Função: WaitSaveDialogForOwner
; ========================================================================
; Descrição:
;   Aguarda até que um diálogo de salvamento (#32770) apareça para
;   um processo específico (owner PID)
;
; Parâmetros:
;   ownerPID  - PID do processo dono do diálogo
;   timeoutMs - Tempo máximo de espera em milissegundos (padrão: 2000)
;
; Retorno:
;   true se o diálogo foi encontrado, false se timeout
;
; Notas:
;   - #32770 é a classe padrão de diálogos do Windows
;   - Verifica se o diálogo pertence ao processo correto
; ========================================================================
WaitSaveDialogForOwner(ownerPID, timeoutMs := 2000) {
    start := A_TickCount  ; Marca o tempo inicial
    
    loop {
        ; Verifica se o tempo limite foi excedido
        if (A_TickCount - start > timeoutMs)
            return false
        
        ; Procura por diálogo de classe #32770
        WinGet, dlgID, ID, ahk_class #32770
        
        if (dlgID) {
            ; Checar se o diálogo pertence ao processo do Psim
            WinGet, opid, PID, ahk_id %dlgID%
            
            ; Nem sempre o PID do dialog == PID do app; então checamos Owner
            WinGet, parentID, ID, ahk_pid %ownerPID%
            
            if (parentID) {
                ; Se há qualquer #32770 ativa, é suficiente na maioria dos casos
                return true
            }
        }
        
        Sleep, 100  ; Aguarda 100ms antes de tentar novamente
    }
}

; ========================================================================
; Função: ToMSYSPath
; ========================================================================
; Descrição:
;   Converte um caminho Windows para formato MSYS/Unix
;
; Parâmetros:
;   winPath - Caminho no formato Windows (ex: "C:\Algo\Com Espaço")
;
; Retorno:
;   Caminho no formato MSYS (ex: "/c/Algo/Com Espaço")
;
; Comportamento:
;   - Extrai a letra do drive (ex: "C")
;   - Remove os dois pontos ("C:")
;   - Substitui barras invertidas por barras normais
;   - Adiciona "/" no início e converte drive para minúscula
; ========================================================================
ToMSYSPath(winPath) {
    ; Extrai a letra do drive (primeiro caractere)
    drive := SubStr(winPath, 1, 1)
    
    ; Remove "C:" do caminho (pega do 3º caractere em diante)
    rest  := SubStr(winPath, 3)
    
    ; Substitui todas as barras invertidas por barras normais
    StringReplace, rest, rest, \, /, All
    
    ; Retorna no formato "/c/resto/do/caminho"
    return "/" . ToLower(drive) . rest
}

; ========================================================================
; Função: ToLower
; ========================================================================
; Descrição:
;   Converte uma string para minúsculas
;
; Parâmetros:
;   s - String a ser convertida
;
; Retorno:
;   String em minúsculas
; ========================================================================
ToLower(s) {
    StringLower, out, s
    return out
}

; ========================================================================
; Função: WinWait (Helper)
; ========================================================================
; Descrição:
;   Versão customizada do WinWait com timeout em milissegundos
;   (o WinWait nativo usa segundos)
;
; Parâmetros:
;   winTitle  - Título ou identificador da janela
;   winText   - Texto na janela (opcional, padrão: "")
;   timeoutMs - Tempo máximo de espera em milissegundos (padrão: 10000)
;
; Retorno:
;   true se a janela foi encontrada, false se timeout
;
; Comportamento:
;   - Verifica a cada 100ms se a janela existe
;   - Retorna imediatamente quando encontrar a janela
;   - Retorna false se o tempo limite for excedido
; ========================================================================
WinWait(winTitle, winText := "", timeoutMs := 10000) {
    start := A_TickCount  ; Marca o tempo inicial
    
    loop {
        ; Verifica se a janela existe
        if WinExist(winTitle, winText)
            return true
        
        ; Verifica se o tempo limite foi excedido
        if (A_TickCount - start > timeoutMs)
            return false
        
        Sleep, 100  ; Aguarda 100ms antes de tentar novamente
    }
}

