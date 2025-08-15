###############################################################################
# CONSTANTES E DEFINICOES DE DADOS
###############################################################################
.data
    # ----------------------------
    # ENDERECOS DO DIGITAL LAB SIM
    # ----------------------------
    DISPLAY:    .word 0xFFFF0010
    LINHA:      .word 0xFFFF0012
    COLUNA:     .word 0xFFFF0014
    
    # ----------------------------
    # MENSAGENS DO SISTEMA
    # ----------------------------
    msg_menu_principal:      .asciiz "\nMenu Principal:\n0 - Menu Frentista\n1 - Abastecer\n2 - Sair\n"
    msg_menu_frentista:      .asciiz "\nMenu Frentista:\n1 - Gasolina Comum\n2 - Gasolina Aditivada\n3 - Alcool\n4 - Voltar\n"
    msg_menu_abastecer:      .asciiz "\nEscolha o combustivel:\n1 - Gasolina Comum\n2 - Gasolina Aditivada\n3 - Alcool\n4 - Voltar\n"
    msg_menu_tipo_abastecimento: .asciiz "\nEscolha o tipo de abastecimento:\n1 - Por litros\n2 - Por valor (R$)\n4 - Voltar\n"
    msg_solicita_quantidade: .asciiz "\nDigite a quantidade (litros):\n"
    msg_solicita_valor:      .asciiz "\nDigite o valor desejado (R$):\n"
    msg_total_pagar:         .asciiz "\nTotal a pagar: R$ "
    msg_preco_atual:         .asciiz "\nPreco atual: R$ "
    msg_novo_preco:          .asciiz "\nDigite novo preco:\n"
    msg_erro:                .asciiz "\nValor invalido! Tente novamente.\n"
    msg_erro_preco:          .asciiz "\nErro: Preco do combustivel nao definido!\n"
    nova_linha:              .asciiz "\n"
    msg_preco_alterado:      .asciiz "Preco alterado com sucesso!\n"
    msg_litros_obtidos:      .asciiz "\nLitros obtidos: "
    msg_abastecendo:         .asciiz "\nAbastecendo... "
    msg_litro:               .asciiz " litro(s)\n"
    msg_concluido:           .asciiz "\nAbastecimento concluido!\n"
    msg_aguardar:            .asciiz "Pressione qualquer tecla para continuar...\n"
    msg_debug_tecla:         .asciiz "Codigo tecla: "
    
    # ----------------------------
    # PRECOS DOS COMBUSTIVEIS
    # ----------------------------
    preco_gas_comum:         .float 5.0
    preco_gas_aditivada:     .float 5.80
    preco_alcool:            .float 4.20
    cem_float:              .float 100.0    # Constante para conversao

    # ----------------------------
    # BUFFER E VARIAVEIS DE TECLADO
    # ----------------------------
    buffer:                  .space 16
    buffer_pos:              .word 0
    ponto:                   .word 0

    # ----------------------------
    # BUFFER E VARIAVEIS DE TECLADO
    # ----------------------------
    tecla_0:     .word 0x11    # Tecla 0
    tecla_1:     .word 0x21    # Tecla 1
    tecla_2:     .word 0x41    # Tecla 2
    tecla_3:     .word 0x81    # Tecla 3
    tecla_4:     .word 18      # Tecla 4
    tecla_5:     .word 0x22    # Tecla 5
    tecla_6:     .word 0x42    # Tecla 6
    tecla_7:     .word 0x82    # Tecla 7
    tecla_8:     .word 0x14    # Tecla 8
    tecla_9:     .word 0x24    # Tecla 9
    tecla_ponto: .word 0x44    # Tecla A
    tecla_enter: .word 0x84    # Tecla B
    tecla_clear: .word 0x18    # Tecla D

    # Display 7 segmentos para mostrar numeros
    digitos: .byte 0x3F,0x06,0x5B,0x4F,0x66,0x6D,0x7D,0x07,0x7F,0x6F
    # Separado para evitar warning do 0x80
    ponto_display: .word 0x80

    # ----------------------------
    # CUPOM FISCAL
    # ----------------------------
    msg_cupom_gerado:        .asciiz "\nCupom fiscal gerado: C:\\Users\\ACER\\Documents\\ORG\\cupom.txt\n"
    msg_erro_arquivo:        .asciiz "\nErro ao criar arquivo do cupom!\n"
    
    cupom_header:           .asciiz "========== POSTO WINX ==========\n"
    cupom_data:             .asciiz "Data: 24/06/2025\n"
    cupom_linha:            .asciiz "-------------------------------------------\n"
    cupom_combustivel:      .asciiz "Combustivel: "
    cupom_gas_comum:        .asciiz "Gasolina Comum\n"
    cupom_gas_aditivada:    .asciiz "Gasolina Aditivada\n"
    cupom_alcool_txt:       .asciiz "Alcool\n"
    cupom_preco_litro:      .asciiz "Preco por litro: R$ "
    cupom_quantidade:       .asciiz "Quantidade: "
    cupom_litros:           .asciiz " litros\n"
    cupom_total:            .asciiz "TOTAL A PAGAR: R$ "
    cupom_footer:           .asciiz "\n========== OBRIGADO PELO DINHEIRO =========\n"
    nome_arquivo:           .asciiz "C:\\Users\\ACER\\Documents\\ORG\\cupom.txt"

.text
.globl main

###############################################################################
# PROGRAMA PRINCIPAL E MENUS
###############################################################################

# ----------------------------
# FUNCAO MAIN 
# ----------------------------
main:
    # Inicializar enderecos Digital Lab Sim nos registradores s0,s1,s2
    lw $s0, DISPLAY  # Valor do visor do numero
    lw $s1, LINHA  # Valor da linha da matriz do teclado
    lw $s2, COLUNA # Valor da coluna da matriz do teclado

    # Inicializar display (mostrar zero)
    lb $t0, digitos # 
    sb $t0, 0($s0)



# ----------------------------
# MENU PRINCIPAL
# ----------------------------
loop_menu_principal:
    # Exibir menu principal e ler opcoes do usuario
    jal exibir_menu_principal    # Chama a funcao que imprime o menu principal
    jal ler_teclado      # Chama a funcao que le uma tecla do teclado matricial
    move $t0, $v0        # Salva a tecla lida em $t0

    # Decidir acao
    lw $t1, tecla_0    # Carrega o valor da tecla 0 em $t1
    beq $t0, $t1, menu_frentista_call   # Se a tecla for 0, vai para o menu frentista

    lw $t1, tecla_1   # Carrega o valor da tecla 1 em $t1
    beq $t0, $t1, menu_abastecer_call   # Se a tecla for 1, vai para o menu de abastecer

    lw $t1, tecla_2   # Carrega o valor da tecla 2 em $t1
    beq $t0, $t1, sair  # Se a tecla for 2, encerra o programa

    j loop_menu_principal  # Se nenhuma das opcoes, volta para o menu principal

menu_frentista_call:
    jal menu_frentista   # Chama o menu frentista
    j loop_menu_principal  # Volta para o menu principal depois que sair do frentista

menu_abastecer_call:
    jal menu_abastecer   # Chama o menu de abastecimento
    j loop_menu_principal  # Volta para o menu principal depois que sair do abastecimento

    
# ----------------------------
# MENU FRENTISTA
# ----------------------------
menu_frentista:
    addi $sp, $sp, -8   # Reserva espaco na pilha (8 bytes)
    sw $ra, 4($sp)    # Salva endereco de retorno na pilha

    frentista_loop:
        li $v0, 4  # Codigo do syscall para imprimir string
        la $a0, msg_menu_frentista       # Carrega endereco da mensagem do menu frentista
        syscall   # Executa o syscall para imprimir

        jal ler_teclado  # Chama funcao para ler tecla do teclado
        move $t0, $v0   # Move a tecla lida para $t0

        # Verificar opcao 1 (Gasolina Comum)
        lw $t1, tecla_1                  # Carrega valor da tecla 1 em $t1
        beq $t0, $t1, alterar_gas_comum  # Se apertou 1, vai alterar preco da gasolina comum

        # Verificar opcao 2 (Gasolina Aditivada)
        lw $t1, tecla_2     # Carrega valor da tecla 2 em $t1
        beq $t0, $t1, alterar_gas_aditivada  # Se apertou 2, vai alterar preco da aditivada

        # Verificar opcao 3 (Alcool)
        lw $t1, tecla_3   # Carrega valor da tecla 3 em $t1
        beq $t0, $t1, alterar_alcool     # Se apertou 3, vai alterar preco do alcool

        # Verificar opcao 4 (Voltar)
        lw $t1, tecla_4   # Carrega valor da tecla 4 em $t1
        beq $t0, $t1, volta_menu_frentista  # Se apertou 4, volta para menu principal

        j frentista_loop    # Se apertou tecla invalida, repete o menu

    alterar_gas_comum:
        la $a0, preco_gas_comum   # Carrega endereco da variavel preco da gasolina comum
        jal alterar_preco       # Chama a funcao para alterar preco
        j frentista_loop     # Volta para o menu frentista

    alterar_gas_aditivada:
        la $a0, preco_gas_aditivada    # Carrega endereco da variavel preco da gasolina aditivada
        jal alterar_preco      # Chama a funcao para alterar preco
        j frentista_loop   # Volta para o menu frentista

    alterar_alcool:
        la $a0, preco_alcool  # Carrega endereco da variavel preco do alcool
        jal alterar_preco    # Chama a funcao para alterar preco
        j frentista_loop     # Volta para o menu frentista

    volta_menu_frentista:
        # Resetar display para 0
        lb $t0, digitos   # Carrega valor do primeiro digito (normalmente 0)
        sb $t0, 0($s0)   # Escreve no display

        # Limpar buffer de teclado
        jal limpar_buffer   # Chama funcao para limpar o buffer do teclado

        # Restaurar contexto e retornar
        lw $ra, 4($sp)  # Recupera endereco de retorno salvo na pilha
        addi $sp, $sp, 8  # Libera espaco da pilha
        jr $ra   # Retorna para quem chamou


# ----------------------------
# ALTERAR PRECO
# ----------------------------
alterar_preco:
    addi  $sp, $sp, -8    # Salva registradores na pilha
    sw    $ra, 4($sp)       # Salva endereco de retorno
    sw    $a0, 0($sp)    # Salva endereco da variavel do preco

    li    $v0, 4     # Mostra "Preco atual: "
    la    $a0, msg_preco_atual
    syscall

    lw    $a0, 0($sp)   # Recupera endereco do preco

    lwc1  $f12, 0($a0)   # Carrega valor atual (float)
    li    $v0, 2   # Syscall para imprimir float
    syscall

    li    $v0, 4    # Mostra "Digite o novo preco:"
    la    $a0, msg_novo_preco
    syscall

    jal   ler_buffer_teclado    # Le string do teclado (buffer)
    jal   converter_buffer    # Converte string para float (retorna em $f0)

    lw    $a0, 0($sp)   # Recupera endereco da variavel do preco
    swc1  $f0, 0($a0)  # Salva novo preco (float) na memoria

    li    $v0, 4    # Mensagem "Preco alterado com sucesso"
    la    $a0, msg_preco_alterado
    syscall

    li    $v0, 4  # Mostra "Preco atual:" novamente
    la    $a0, msg_preco_atual
    syscall

    lw    $a0, 0($sp)  # Recupera endereco da variavel do preco
    lwc1  $f12, 0($a0)  # Carrega o valor float
    li    $v0, 2   # Syscall para imprimir float
    syscall

    li    $v0, 4   # Pula linha pra finalizar
    la    $a0, nova_linha
    syscall

    lw    $ra, 4($sp)   # Recupera endereco de retorno
    addi  $sp, $sp, 8   # Libera espaco da pilha
    jr    $ra                     


# ----------------------------
# MENU ABASTECER
# ----------------------------
menu_abastecer:
    addi  $sp, $sp, -4    # Salva endereco de retorno na pilha
    sw    $ra, 0($sp)

    abastecer_loop:
        li    $v0, 4         # Mostra o menu de abastecimento
        la    $a0, msg_menu_abastecer
        syscall

        jal   ler_teclado    # Le a tecla pressionada
        move  $t0, $v0        # Salva tecla em $t0

        # Verificar opcoes
        lw    $t1, tecla_1
        beq   $t0, $t1, escolheu_gas_comum

        lw    $t1, tecla_2
        beq   $t0, $t1, escolheu_gas_aditivada

        lw    $t1, tecla_3
        beq   $t0, $t1, escolheu_alcool

        lw    $t1, tecla_4
        beq   $t0, $t1, volta_menu_principal_abastecer  # Volta para o menu principal

        j     abastecer_loop     # Se opcao invalida, repete o menu

    escolheu_gas_comum:
        la    $a0, preco_gas_comum     # Carrega endereco do preco da gasolina comum
        jal   menu_tipo_abastecimento  # Chama menu de tipo de abastecimento
        j     abastecer_loop

    escolheu_gas_aditivada:
        la    $a0, preco_gas_aditivada  # Carrega endereco do preco da gasolina aditivada
        jal   menu_tipo_abastecimento
        j     abastecer_loop

    escolheu_alcool:
        la    $a0, preco_alcool     # Carrega endereco do preco do alcool
        jal   menu_tipo_abastecimento
        j     abastecer_loop

    volta_menu_principal_abastecer:
        jal   limpar_buffer   # Limpa buffer de teclado

        lw    $ra, 0($sp)     # Recupera endereco de retorno
        addi  $sp, $sp, 4    # Libera espaco da pilha
        jr    $ra    

        




###############################################################################
# OPERACOES DE ABASTECIMENTO
###############################################################################

# ----------------------------
# TIPOS DE ABASTECIMENTO
# ----------------------------
# menu_tipo_abastecimento: escolher abastecer por litro ou por valor
# Recebe em $a0 o endereco do preco do combustivel
menu_tipo_abastecimento:
    addi  $sp, $sp, -8   # Reserva espaco na pilha
    sw    $ra, 4($sp)      # Salva endereco de retorno
    sw    $a0, 0($sp)    # Salva endereco do preco

    tipo_loop:
        li    $v0, 4    # Mostra o menu de tipo de abastecimento
        la    $a0, msg_menu_tipo_abastecimento
        syscall

        jal   ler_teclado     # Le a tecla pressionada
        move  $t0, $v0    # Salva tecla em $t0

        lw    $t1, tecla_1
        beq   $t0, $t1, por_litros    # Se tecla 1, abastecer por litros

        lw    $t1, tecla_2
        beq   $t0, $t1, por_valor  # Se tecla 2, abastecer por valor

        lw    $t1, tecla_4
        beq   $t0, $t1, volta_menu_combustivel  # Tecla 4 volta ao menu anterior

        j     tipo_loop   # Se tecla invalida, repete o menu

    por_litros:
        lw    $a0, 0($sp)    # Recupera endereco do preco
        jal   abastecer_por_litros     # Chama rotina de abastecimento por litros
        j     tipo_loop

    por_valor:
        lw    $a0, 0($sp)  # Recupera endereco do preco
        jal   abastecer_por_valor  # Chama rotina de abastecimento por valor
        j     tipo_loop

    volta_menu_combustivel:
        # Verifica se $s0 contem endereco valido do display
        li    $t9, 0xFFFF0000
        blt   $s0, $t9, endereco_invalido   # Se menor que limite inferior, endereco invalido
        li    $t9, 0xFFFF1000
        bge   $s0, $t9, endereco_invalido  # Se maior ou igual ao limite superior, invalido

        j     continua_volta     # Se endereco valido, continua

    endereco_invalido:
        lw    $s0, DISPLAY    # Recarrega endereco correto do display
        lb    $t0, digitos    # Carrega digito 0
        sb    $t0, 0($s0)      # Zera o display

    continua_volta:
        addi  $sp, $sp, -4   # Reserva mais 4 bytes na pilha
        sw    $s0, 0($sp)     # Salva $s0 na pilha

        lb    $t0, digitos    # Carrega digito 0
        sb    $t0, 0($s0)     # Zera o display

        jal   limpar_buffer   # Limpa buffer do teclado

        lw    $s0, 0($sp)     # Restaura $s0
        addi  $sp, $sp, 4     # Libera espaco da pilha

        lw    $ra, 4($sp)     # Recupera endereco de retorno
        addi  $sp, $sp, 8     # Libera espaco da pilha
        jr    $ra                         



# ----------------------------
# ABASTECER POR LITROS
# ----------------------------
# abastecer_por_litros: ler quantidade em litros e calcular valor
abastecer_por_litros:
    addi  $sp, $sp, -20    # Reserva espaco na pilha
    sw    $ra, 16($sp)        # Salva endereco de retorno
    sw    $a0, 12($sp)    # Salva endereco do preco

    # Solicita quantidade em litros
    li    $v0, 4
    la    $a0, msg_solicita_quantidade
    syscall

    jal   ler_buffer_teclado    # Le quantidade digitada (string)
    jal   converter_buffer      # Converte para float em $f0

    swc1  $f0, 8($sp)   # Salva quantidade em litros

    # Carrega preco do combustivel
    lw    $t0, 12($sp)    # Recupera endereco do preco
    lwc1  $f1, 0($t0)     # Carrega preco (float)
    swc1  $f1, 4($sp)    # Salva preco na pilha

    # Calcula total = litros * preco
    mul.s $f2, $f0, $f1
    swc1  $f2, 0($sp)     # Salva total na pilha

    # Mostra total a pagar
    li    $v0, 4
    la    $a0, msg_total_pagar
    syscall

    mov.s $f12, $f2      # Prepara total para printar
    li    $v0, 2          # Syscall para float
    syscall

    li    $v0, 4
    la    $a0, nova_linha    # Pula linha
    syscall

    # Simula abastecimento com a quantidade
    lwc1  $f12, 8($sp)         # Carrega quantidade
    jal   simular_abastecimento

    # Espera confirmacao do usuario
    jal   aguardar_tecla

    # Determina tipo de combustivel para gerar cupom
    lw    $t0, 12($sp)       # Endereco do preco

    la    $t1, preco_gas_comum
    beq   $t0, $t1, cupom_comum_litros

    la    $t1, preco_gas_aditivada
    beq   $t0, $t1, cupom_aditivada_litros

    la    $t1, preco_alcool
    beq   $t0, $t1, cupom_alcool_litros

    j     fim_abastecer_litros

cupom_comum_litros:
    li    $a0, 1        # Codigo do combustivel (1 = comum)
    j     gerar_cupom_litros

cupom_aditivada_litros:
    li    $a0, 2           # Codigo (2 = aditivada)
    j     gerar_cupom_litros

cupom_alcool_litros:
    li    $a0, 3      # Codigo (3 = alcool)

gerar_cupom_litros:
    lwc1  $f0, 8($sp)   # Quantidade em litros
    lwc1  $f1, 4($sp)    # Preco por litro
    lwc1  $f2, 0($sp)    # Total a pagar
    jal   gerar_cupom   # Chama funcao gerar cupom

fim_abastecer_litros:
    lw    $ra, 16($sp)     # Recupera endereco de retorno
    addi  $sp, $sp, 20     # Libera espaco da pilha
    jr    $ra                          


# ----------------------------
# ABASTECER POR VALOR
# ----------------------------
# abastecer_por_valor: ler valor em R$, calcular litros
abastecer_por_valor:
    addi  $sp, $sp, -20       # Reserva espaco na pilha
    sw    $ra, 16($sp)     # Salva endereco de retorno
    sw    $a0, 12($sp)       # Salva endereco do preco

    # Solicita valor em reais
    li    $v0, 4
    la    $a0, msg_solicita_valor
    syscall

    jal   ler_buffer_teclado   # Le valor digitado (string)
    jal   converter_buffer   # Converte para float em $f0

    swc1  $f0, 0($sp)    # Salva total (valor pago) na pilha

    # Carrega preco do combustivel
    lw    $t0, 12($sp)    # Recupera endereco do preco
    lwc1  $f1, 0($t0)      # Carrega preco (float)
    swc1  $f1, 4($sp)     # Salva preco na pilha

    # Calcula litros = valor / preco
    div.s $f2, $f0, $f1
    swc1  $f2, 8($sp)    # Salva quantidade de litros

    # Mostra quantidade de litros
    li    $v0, 4
    la    $a0, msg_litros_obtidos
    syscall

    mov.s $f12, $f2    # Prepara quantidade para printar
    li    $v0, 2       # Syscall para float
    syscall

    li    $v0, 4
    la    $a0, msg_litro    # Mostra "litros"
    syscall

    # Simula abastecimento com a quantidade
    mov.s $f12, $f2
    jal   simular_abastecimento

    # Espera confirmacao do usuario
    jal   aguardar_tecla

    # Determina tipo de combustivel para gerar cupom
    lw    $t0, 12($sp)          # Endereco do preco

    la    $t1, preco_gas_comum
    beq   $t0, $t1, cupom_comum_valor

    la    $t1, preco_gas_aditivada
    beq   $t0, $t1, cupom_aditivada_valor

    la    $t1, preco_alcool
    beq   $t0, $t1, cupom_alcool_valor

    j     fim_abastecer_valor

cupom_comum_valor:
    li    $a0, 1        # Codigo do combustivel (1 = comum)
    j     gerar_cupom_valor

cupom_aditivada_valor:
    li    $a0, 2          # Codigo (2 = aditivada)
    j     gerar_cupom_valor

cupom_alcool_valor:
    li    $a0, 3       # Codigo (3 = alcool)

gerar_cupom_valor:
    lwc1  $f0, 8($sp)          # Quantidade (litros)
    lwc1  $f1, 4($sp)          # Preco por litro
    lwc1  $f2, 0($sp)          # Total (valor pago)
    jal   gerar_cupom          # Chama funcao gerar cupom

fim_abastecer_valor:
    lw    $ra, 16($sp)       # Recupera endereco de retorno
    addi  $sp, $sp, 20       # Libera espaco da pilha
    jr    $ra                         


# ----------------------------
# SIMULACAO DE ABASTECIMENTO
# ----------------------------
# simular_abastecimento (1 litro/segundo)
simular_abastecimento:
    addi  $sp, $sp, -4        # Reserva espaco na pilha
    sw    $ra, 0($sp)        # Salva endereco de retorno

    # $f12 contem a quantidade de litros (float)

    # Converte quantidade para inteiro (para usar no loop)
    cvt.w.s $f0, $f12
    mfc1  $t0, $f0      # $t0 = quantidade (inteiro)

    # Mostra mensagem "Abastecendo..."
    li    $v0, 4
    la    $a0, msg_abastecendo
    syscall

    li    $t1, 1    # Inicializa contador em 1

    loop_abastecimento:
        bgt   $t1, $t0, fim_simulacao     # Sai do loop quando contador > quantidade

        # Mostra progresso no display (ultimo digito do contador)
        rem   $t2, $t1, 10      # Calcula unidade (contador % 10)
        la    $t3, digitos     # Endereco da tabela de digitos
        add   $t3, $t3, $t2
        lb    $t4, 0($t3)    # Le digito
        sb    $t4, 0($s0)     # Mostra no display

        # Mostra progresso na tela (número + "litros")
        move  $a0, $t1
        li    $v0, 1   # Syscall para printar inteiro
        syscall

        li    $v0, 4
        la    $a0, msg_litro   # Mostra "litros"
        syscall

        # Delay de 1 segundo (1000 milissegundos)
        li    $v0, 32
        li    $a0, 1000
        syscall

        addi  $t1, $t1, 1     # Incrementa contador
        j     loop_abastecimento    # Repete o loop

    fim_simulacao:
        # Mostra "Abastecimento concluido!"
        li    $v0, 4
        la    $a0, msg_concluido
        syscall

        # Restaura endereco de retorno
        lw    $ra, 0($sp)
        addi  $sp, $sp, 4     # Libera espaco da pilha
        jr    $ra              # Retorna

        
        



###############################################################################
# OPERACOES DE TECLADO E DISPLAY
###############################################################################

# ----------------------------
# LEITURA DE TECLADO
# ----------------------------
ler_teclado:
    li $t0, 0              # Linha inicial
    
    proxima_linha:
        li $t1, 1
        sllv $t1, $t1, $t0     # 1 << linha
        sb $t1, 0($s1)         # Ativa linha
    
        li $v0, 32             # Pequeno delay
        li $a0, 20
        syscall
    
        lb $v1, 0($s2)         # Ler coluna
        andi $v1, $v1, 0xFF    # Garante que sao usamos o byte inferior
        bnez $v1, tecla_pressionada
    
        addi $t0, $t0, 1       # Proxima linha
        li $t1, 4
        blt $t0, $t1, proxima_linha
    
        j ler_teclado          # Nenhuma tecla pressionada

    tecla_pressionada:
        move $v0, $v1          # Retorna codigo da tecla
    
    espera_soltar:
        lb $t1, 0($s2)
        andi $t1, $t1, 0xFF    # Garante que sao usamos o byte inferior
        bnez $t1, espera_soltar
    
    jr $ra
    
    
# ----------------------------
# MANIPULACAO DE BUFFER
# ----------------------------
ler_buffer_teclado:
    addi $sp, $sp, -4
    sw $ra, 0($sp)
    
    jal limpar_buffer       # Limpa buffer e variaveis

ler_buffer_loop:    
    jal ler_teclado         # Ler codigo da tecla
    move $t0, $v0           # codigo da tecla

    # Comparar tecla enter
    lw $t1, tecla_enter
    beq $t0, $t1, fim_leitura

    # Comparar tecla clear
    lw $t1, tecla_clear
    beq $t0, $t1, clear_buffer

    # Comparar tecla ponto
    lw $t1, tecla_ponto
    beq $t0, $t1, insere_ponto

    # Verificar se tecla eh numero 0-9
    lw $t1, tecla_0
    beq $t0, $t1, eh_digito
    lw $t1, tecla_1
    beq $t0, $t1, eh_digito
    lw $t1, tecla_2
    beq $t0, $t1, eh_digito
    lw $t1, tecla_3
    beq $t0, $t1, eh_digito
    lw $t1, tecla_4
    beq $t0, $t1, eh_digito
    lw $t1, tecla_5
    beq $t0, $t1, eh_digito
    lw $t1, tecla_6
    beq $t0, $t1, eh_digito
    lw $t1, tecla_7
    beq $t0, $t1, eh_digito
    lw $t1, tecla_8
    beq $t0, $t1, eh_digito
    lw $t1, tecla_9
    beq $t0, $t1, eh_digito

    j ler_buffer_loop

eh_digito:
    # Converter codigo da tecla para ASCII
    lw $t5, tecla_0
    beq $t0, $t5, codigo_0
    lw $t5, tecla_1
    beq $t0, $t5, codigo_1
    lw $t5, tecla_2
    beq $t0, $t5, codigo_2
    lw $t5, tecla_3
    beq $t0, $t5, codigo_3
    lw $t5, tecla_4
    beq $t0, $t5, codigo_4
    lw $t5, tecla_5
    beq $t0, $t5, codigo_5
    lw $t5, tecla_6
    beq $t0, $t5, codigo_6
    lw $t5, tecla_7
    beq $t0, $t5, codigo_7
    lw $t5, tecla_8
    beq $t0, $t5, codigo_8
    lw $t5, tecla_9
    beq $t0, $t5, codigo_9
    j ler_buffer_loop

codigo_0:  # Colocar caracteres correspondentess
    li $t4, 48
    j insere_caractere
codigo_1:
    li $t4, 49
    j insere_caractere
codigo_2:
    li $t4, 50
    j insere_caractere
codigo_3:
    li $t4, 51
    j insere_caractere
codigo_4:
    li $t4, 52
    j insere_caractere
codigo_5:
    li $t4, 53
    j insere_caractere
codigo_6:
    li $t4, 54
    j insere_caractere
codigo_7:
    li $t4, 55
    j insere_caractere
codigo_8:
    li $t4, 56
    j insere_caractere
codigo_9:
    li $t4, 57
    j insere_caractere

insere_ponto:
    # Verifica se ponto ja foi digitado
    lw $t3, ponto
    bnez $t3, ler_buffer_loop  # Se ja tem ponto, ignora

    # Verifica limite do buffer
    lw $t6, buffer_pos
    li $t7, 15
    bge $t6, $t7, ler_buffer_loop  # Buffer cheio

    # Insere ponto no buffer
    la $t8, buffer
    add $t8, $t8, $t6
    li $t4, 46             # ASCII do ponto '.'
    sb $t4, 0($t8)         # Armazena no buffer

    # Atualiza display
    lw $t7, ponto_display  # carrega o valor do ponto no display
    sb $t7, 0($s0)  # liga ele

    # Atualiza posicao e flag
    addi $t6, $t6, 1 # adicionar 1 a posicao do buffer
    sw $t6, buffer_pos # salvar
    li $t9, 1 #  carregar 1
    sw $t9, ponto # salvar na variavel do ponto

    j ler_buffer_loop # pula para a leitura do teclado

insere_caractere:
    # Verifica se ja chegou no limite do buffer (maximo de 15 posicoes)
    lw $t6, buffer_pos  
    li $t7, 15
    bge $t6, $t7, ler_buffer_loop  # Se buffer cheio, volta para a leitura

    # Adiciona o caractere no buffer
    la $t8, buffer        # Carrega endereco inicial do buffer
    add $t8, $t8, $t6     # Move para a posicao atual do buffer
    sb $t4, 0($t8)        # Armazena o caractere ($t4) no buffer

    # Verifica se deve atualizar o display com o caractere inserido
    li $t9, '0'
    blt $t4, $t9, nao_mostra_display  # Se menor que '0', nao mostra
    li $t9, '9'
    ble $t4, $t9, mostra_display   # Se entre '0' e '9', mostra
    li $t9, '.'
    beq $t4, $t9, mostra_ponto        # Se for ponto, mostra simbolo especial
    j nao_mostra_display              # Senao, nao mostra nada

mostra_display:
    # Converte caractere de digito em valor para o display
    subi $t7, $t4, 48      # Converte de ASCII para indice
    la $t8, digitos      # Carrega endereco do vetor de digitos
    add $t8, $t8, $t7    # Pega valor do display correspondente
    lb $t7, 0($t8)     # Carrega byte correspondente
    sb $t7, 0($s0)       # Mostra no display 
    j atualiza_buffer

mostra_ponto:
    # Mostra ponto decimal no display
    lw $t7, ponto_display  # Carrega valor que representa o ponto
    sb $t7, 0($s0)         # Escreve no display
    j atualiza_buffer

atualiza_buffer:
    # Atualiza a posicao do buffer e verifica se eh um ponto
    addi $t6, $t6, 1       # Incrementa posicao do buffer
    sw $t6, buffer_pos     # Atualiza variavel de posicao

    li $t9, '.'
    beq $t4, $t9, set_ponto_flag  # Se o caractere foi ponto, ativa flag
    j ler_buffer_loop

nao_mostra_display:
    # Nao atualiza display, apenas volta para leitura
    j ler_buffer_loop

set_ponto_flag:
    # Ativa a flag que indica que ja tem ponto no buffer
    li $t9, 1
    sw $t9, ponto
    j ler_buffer_loop

clear_buffer:
    # Limpa o buffer chamando a funcao limpar_buffer
    jal limpar_buffer
    j ler_buffer_loop

fim_leitura:
    # Insere zero (null) no final do buffer para terminar a string
    lw $t6, buffer_pos
    la $t8, buffer
    add $t8, $t8, $t6
    sb $zero, 0($t8)

    # Recupera endereco de retorno e volta da funcao
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# limpar_buffer: zera buffer de entrada
limpar_buffer:
    la $t0, buffer        # Carrega endereco inicial do buffer
    li $t1, 0           # Inicializa contador

limpar_loop:
    sb $zero, 0($t0)    # Escreve zero (byte) na posicao atual do buffer
    addi $t0, $t0, 1    # Move para proxima posicao do buffer
    addi $t1, $t1, 1     # Incrementa contador

    li $t2, 16             # Tamanho total do buffer (16 bytes)
    blt $t1, $t2, limpar_loop  # Se ainda nao chegou no fim, repete

    sw $zero, buffer_pos   # Reseta a variavel que guarda a posicao do buffer
    sw $zero, ponto        # Reseta a flag do ponto
    jr $ra            


# ----------------------------
# CONVERSÃO DE VALORES
# ----------------------------
converter_buffer:
    # Salva registrador de retorno
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    # Inicializa variaveis
    la $t0, buffer       # Ponteiro para buffer
    li $t1, 0          # Parte inteira
    li $t2, 0         # Parte decimal
    li $t3, 0        # Contador de casas decimais
    li $t4, 0          # Flag que indica se encontrou ponto

converter_loop:
    lb $t5, 0($t0)     # Le caractere atual do buffer
    beqz $t5, fim_conversao  # Se caractere for zero (fim da string), sai

    li $t6, '.'
    beq $t5, $t6, encontrou_ponto  # Se for ponto, ativa flag e segue

    subi $t5, $t5, 48    # Converte caractere de ASCII para inteiro

    beqz $t4, parte_inteira  # Se nao encontrou ponto, processa como inteira

    # Parte decimal
    mul $t2, $t2, 10     # Multiplica parte decimal anterior por 10
    add $t2, $t2, $t5    # Soma novo digito
    addi $t3, $t3, 1     # Incrementa contador de casas decimais
    j proximo_digito

parte_inteira:
    mul $t1, $t1, 10     # Multiplica parte inteira anterior por 10
    add $t1, $t1, $t5  # Soma novo digito
    j proximo_digito

encontrou_ponto:
    li $t4, 1          # Ativa flag indicando que encontrou ponto
    j proximo_digito

proximo_digito:
    addi $t0, $t0, 1   # Avanca para proximo caractere
    j converter_loop

fim_conversao:
    # Converte parte inteira para float
    mtc1 $t1, $f0
    cvt.s.w $f0, $f0

    # Se nao tem parte decimal, termina
    beqz $t3, fim_converter

    # Converte parte decimal para float
    mtc1 $t2, $f1
    cvt.s.w $f1, $f1

    # Calcula 10 elevado ao numero de casas decimais
    li $t6, 1
    move $t8, $t3  # Copia contador

potencia_loop:
    beqz $t8, divide_decimal   # Se contador ($t8) for zero, fim do loop

    li $t7, 10         # Valor base 10
    mul $t6, $t6, $t7     # Multiplica acumulador ($t6) por 10

    subi $t8, $t8, 1    # Decrementa contador
    j potencia_loop    # Repete enquanto $t8 > 0


divide_decimal:
    # Converte divisor (10^casas) para float
    mtc1 $t6, $f2
    cvt.s.w $f2, $f2

    # Divide parte decimal pelo divisor
    div.s $f1, $f1, $f2

    # Soma parte inteira com decimal
    add.s $f0, $f0, $f1

fim_converter:
    # Restaura registrador de retorno e retorna
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra

# float_para_string: converte float em $f12 para string no buffer
float_para_string:
    addi $sp, $sp, -4
    sw $ra, 0($sp)
    
    # Limpar buffer primeiro
    jal limpar_buffer
    
    # Separar parte inteira e decimal
    cvt.w.s $f0, $f12      # converter para inteiro (trunca)
    mfc1 $t0, $f0          # parte inteira em $t0
    
    # Converter inteira para float novamente para subtrair
    mtc1 $t0, $f1
    cvt.s.w $f1, $f1       # parte inteira como float
    
    # Calcular parte decimal: original - inteira
    sub.s $f2, $f12, $f1   # parte decimal em $f2
    
    # Converter parte inteira para string
    la $t1, buffer         # ponteiro do buffer
    li $t2, 0              # contador de digitos
    
    # Se parte inteira eh 0
    bnez $t0, conv_parte_inteira   # Se parte inteira nao for zero, vai para conversao normal

    li $t3, '0'         # Carrega caractere '0' em $t3
    sb $t3, 0($t1)      # Escreve '0' na posicao atual do buffer
    addi $t1, $t1, 1     # Avanca ponteiro do buffer
    addi $t2, $t2, 1     # Incrementa contador de caracteres

    j adicionar_ponto       # Pula conversao da parte inteira e vai direto adicionar ponto


conv_parte_inteira:
    # Pilha para armazenar digitos (para ordem correta)
    addi $sp, $sp, -40     # espaco para ate 10 digitos
    move $t4, $sp          # ponteiro da pilha de digitos
    li $t5, 0              # contador de digitos na pilha
    
extrair_digitos:
    # Enquanto parte inteira for diferente de zero
    beqz $t0, inserir_digitos

    li $t6, 10
    div $t0, $t6   # Divide parte inteira por 10
    mfhi $t7      # resto -> digito atual
    mflo $t0       # quociente -> parte inteira restante

    addi $t7, $t7, 48     # Converte digito para ASCII
    sb $t7, 0($t4)        # Armazena na pilha (memoria temporaria)
    addi $t4, $t4, 1      # Move ponteiro da pilha
    addi $t5, $t5, 1      # Conta digitos armazenados
    j extrair_digitos     # Continua extracao


inserir_digitos:
    subi $t4, $t4, 1       # Volta para o ultimo digito na pilha

inserir_loop:
    beqz $t5, fim_parte_inteira  # Se terminou, sai do loop

    lb $t7, 0($t4)     # Le digito da pilha
    sb $t7, 0($t1)       # Escreve no buffer
    addi $t1, $t1, 1   # Avanca buffer
    addi $t2, $t2, 1       # Conta total de caracteres no buffer

    subi $t4, $t4, 1     # Volta na pilha
    subi $t5, $t5, 1    # Decrementa contador de digitos
    j inserir_loop      # Continua

fim_parte_inteira:
    addi $sp, $sp, 40   # Libera espaco da pilha (restaura stack)


adicionar_ponto:
    li $t3, '.'       # Caractere ponto (.)
    sb $t3, 0($t1)       # Escreve no buffer
    addi $t1, $t1, 1      # Avanca buffer
    addi $t2, $t2, 1      # Conta caracteres

    # Processa parte decimal
    la $t9, cem_float      # Endereco que guarda 100.0 em float
    lwc1 $f3, 0($t9)       # Carrega 100.0
    mul.s $f2, $f2, $f3   # Multiplica parte decimal por 100

    cvt.w.s $f2, $f2       # Converte para inteiro
    mfc1 $t0, $f2          # Parte decimal em inteiro

    # Extrai dois digitos decimais
    li $t6, 10
    div $t0, $t6
    mfhi $t7          # Segundo digito decimal
    mflo $t8          # Primeiro digito decimal

    # Escreve primeiro digito
    addi $t8, $t8, 48
    sb $t8, 0($t1)
    addi $t1, $t1, 1

    # Escreve segundo digito
    addi $t7, $t7, 48
    sb $t7, 0($t1)
    addi $t1, $t1, 1

    # Termina string com caractere nulo (zero)
    sb $zero, 0($t1)

    # Recupera endereco de retorno e sai
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra
   




###############################################################################
# OPERACOES DE CUPOM FISCAL
###############################################################################

# ----------------------------
# GERACAO DE CUPOM
# ----------------------------
gerar_cupom:
    # Salvar registradores e parametros na pilha
    addi $sp, $sp, -20
    sw $ra, 16($sp)     # Salva endereco de retorno
    sw $a0, 12($sp)     # Tipo de combustivel
    swc1 $f0, 8($sp)    # Quantidade
    swc1 $f1, 4($sp)    # Preco
    swc1 $f2, 0($sp)    # Total a pagar

    # Abrir arquivo para escrita
    li $v0, 13          # Syscall abrir arquivo
    la $a0, nome_arquivo
    li $a1, 1           # Modo escrita
    li $a2, 0
    syscall

    bltz $v0, erro_cupom  # Se retorno < 0, erro ao abrir
    move $s0, $v0         # Salva descritor do arquivo

    # Escrever cabecalho
    li $v0, 15       # Define syscall para escrever em arquivo
    move $a0, $s0        # Coloca o descritor do arquivo no registrador $a0
    la $a1, cupom_header    # Carrega o endereco da string do cabecalho
    li $a2, 33        # Define o tamanho da string a ser escrita
    syscall

    li $v0, 15              
    move $a0, $s0           
    la $a1, cupom_data   # Carrega endereco da string da data
    li $a2, 17              
    syscall

    li $v0, 15              
    move $a0, $s0           
    la $a1, cupom_linha     # Carrega endereco da string separadora
    li $a2, 44              
    syscall

    li $v0, 15              
    move $a0, $s0           
    la $a1, cupom_combustivel   # Carrega endereco da string "combustivel: "
    li $a2, 13              
    syscall

    lw $t0, 12($sp)  # Recupera tipo de combustivel salvo na pilha
    li $t1, 1           # Carrega valor 1 para comparar com tipo
    beq $t0, $t1, cupom_tipo_comum     # Se tipo == 1, pula para gasolina comum
    li $t1, 2               # Carrega valor 2 para comparar com tipo
    beq $t0, $t1, cupom_tipo_aditivada # Se tipo == 2, pula para gasolina aditivada
    li $t1, 3               # Carrega valor 3 para comparar com tipo
    beq $t0, $t1, cupom_tipo_alcool    # Se tipo == 3, pula para alcool
    j continua_cupom


# Escrita dos tipos de combustivel
cupom_tipo_comum:
    li $v0, 15
    move $a0, $s0
    la $a1, cupom_gas_comum
    li $a2, 15
    syscall
    j continua_cupom

cupom_tipo_aditivada:
    li $v0, 15
    move $a0, $s0
    la $a1, cupom_gas_aditivada
    li $a2, 19
    syscall
    j continua_cupom

cupom_tipo_alcool:
    li $v0, 15
    move $a0, $s0
    la $a1, cupom_alcool_txt
    li $a2, 7
    syscall


# escrita dos dados do cupom
continua_cupom:
    # Escrever "Preco por litro: R$ "
    li $v0, 15
    move $a0, $s0
    la $a1, cupom_preco_litro
    li $a2, 20
    syscall

    # Converter Preco para string e escrever
    lwc1 $f12, 4($sp)   # Preco
    jal float_para_string
    li $v0, 15
    move $a0, $s0
    la $a1, buffer      # string do Preco
    li $a2, 10          # tamanho aproximado
    syscall

    # Nova linha
    li $v0, 15
    move $a0, $s0
    la $a1, nova_linha
    li $a2, 1
    syscall

    # Escrever "Quantidade: "
    li $v0, 15
    move $a0, $s0
    la $a1, cupom_quantidade
    li $a2, 12
    syscall

    # Converter quantidade para string e escrever
    lwc1 $f12, 8($sp)   # quantidade
    jal float_para_string
    li $v0, 15
    move $a0, $s0
    la $a1, buffer
    li $a2, 10
    syscall

    # Escrever " litros"
    li $v0, 15
    move $a0, $s0
    la $a1, cupom_litros
    li $a2, 8
    syscall

    # Linha separadora
    li $v0, 15
    move $a0, $s0
    la $a1, cupom_linha
    li $a2, 44
    syscall

    # Escrever "TOTAL A PAGAR: R$ "
    li $v0, 15
    move $a0, $s0
    la $a1, cupom_total
    li $a2, 18
    syscall

    # Converter total para string e escrever
    lwc1 $f12, 0($sp)   # total
    jal float_para_string
    li $v0, 15
    move $a0, $s0
    la $a1, buffer
    li $a2, 10
    syscall

    # Footer
    li $v0, 15
    move $a0, $s0
    la $a1, cupom_footer
    li $a2, 46
    syscall

    # Fechar arquivo
    li $v0, 16
    move $a0, $s0
    syscall

    # Confirmar geracao
    li $v0, 4
    la $a0, msg_cupom_gerado
    syscall

    j fim_cupom

erro_cupom:
    li $v0, 4
    la $a0, msg_erro_arquivo
    syscall

fim_cupom:
    # Restaurar registradores
    lw $ra, 16($sp)
    addi $sp, $sp, 20
    jr $ra




###############################################################################
# UTILITARIOS E FINALIZACAO
###############################################################################

# ----------------------------
# FUNCOES AUXILIARES
# ----------------------------
# exibir_menu_principal na tela
exibir_menu_principal:
    li $v0, 4       # Codigo do syscall para imprimir string
    la $a0, msg_menu_principal   # Carrega o endereco da mensagem do menu principal
    syscall 
    jr $ra 
    
  
# aguardar_tecla: aguarda qualquer tecla ser pressionada
aguardar_tecla:
    addi $sp, $sp, -4        # Aloca espaco na pilha para salvar $ra
    sw $ra, 0($sp)      # Salva endereco de retorno na pilha
    
    li $v0, 4      # Define syscall para imprimir string
    la $a0, msg_aguardar   # Carrega endereco da mensagem para imprimir
    syscall

    jal ler_teclado    # Chama funcao que le o teclado
    
    lw $ra, 0($sp)     # Restaura endereco de retorno da pilha
    addi $sp, $sp, 4     # Libera espaco da pilha
    jr $ra             

# ----------------------------
# FINALIZACAO DO PROGRAMA
# ----------------------------
sair:
    li $v0, 10 # encerra o programa
    syscall
