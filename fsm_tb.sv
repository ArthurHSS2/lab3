`timescale 1ns / 1ps

module fsm_tb;

    // -------------------------------------------------------------------------
    // Sinais de estimulo e observacao
    // -------------------------------------------------------------------------
    logic       clk;
    logic       rst_n;
    logic [3:0] btn;  // 4-bit button input
    logic       led;   // Single LED output

    // -------------------------------------------------------------------------
    // Instancia do DUT (Device Under Test)
    // -------------------------------------------------------------------------
    fsm dut (
        .clk   (clk),
        .rst_n (rst_n),
        .btn   (btn),
        .led   (led)
    );

    // -------------------------------------------------------------------------
    // Geracao de clock: periodo de 20ns -> 50 MHz
    // -------------------------------------------------------------------------
    initial clk = 0;
    always #10 clk = ~clk;

    // -------------------------------------------------------------------------
    // Task: pressiona o botao por alguns ciclos e solta
    //   - btn e ativo baixo na placa, mas aqui simulamos como ativo baixo:
    //     btn = 0 quando pressionado, btn = 1 quando solto
    //   - hold_cycles: quantos ciclos o botao fica pressionado
    // -------------------------------------------------------------------------
    task press_button(input int hold_cycles, input int btn_index);
        @(negedge clk);
        btn = 4'b1111;                     // Nenhum botao pressionado
        btn[btn_index] = 1'b0;             // Pressiona o botao específico
        repeat (hold_cycles) @(posedge clk);  // Aguarda o ciclo de pressão
        @(negedge clk);
        btn[btn_index] = 1'b1;             // Solta o botao
        repeat (3) @(posedge clk);         // Aguarda estabilizar
    endtask

    // -------------------------------------------------------------------------
    // Task: verifica o estado do LED e imprime resultado
    // -------------------------------------------------------------------------
    task check_state(input logic expected, input string msg);
        @(negedge clk);
        if (led === expected)
            $display("[PASS] %s | led = %b", msg, led);
        else
            $display("[FAIL] %s | esperado = %b, obtido = %b",
                     msg, expected, led);
    endtask

    // -------------------------------------------------------------------------
    // Sequencia de testes
    // -------------------------------------------------------------------------
    initial begin
        // Condicao inicial
        rst_n = 1'b1;
        btn   = 4'b1111;  // Nenhum botao pressionado inicialmente

        // ------------------------------------------------------------------
        // Teste 1: Reset
        // ------------------------------------------------------------------
        $display("\n=== Teste 1: Reset ===");
        rst_n = 1'b0;
        repeat (3) @(posedge clk);
        rst_n = 1'b1;
        @(posedge clk);
        check_state(1'b0, "Apos reset -> idle");

        // ------------------------------------------------------------------
        // Teste 2: Avanca de idle -> test2 -> test3 -> test4 -> unlocked
        // ------------------------------------------------------------------
        $display("\n=== Teste 2: Ciclo completo de estados ===");

        press_button(2, 0);  // Pressiona o botao 0 (idle -> test2)
        check_state(1'b1, "1 pressionamento -> test2");

        press_button(2, 1);  // Pressiona o botao 1 (test2 -> test3)
        check_state(1'b0, "2 pressionamentos -> test3");

        press_button(2, 1);  // Pressiona o botao 1 novamente (test3 -> test4)
        check_state(1'b1, "3 pressionamentos -> test4");

        press_button(2, 3);  // Pressiona o botao 3 (test4 -> unlocked)
        check_state(1'b0, "4 pressionamentos -> unlocked");

        // ------------------------------------------------------------------
        // Teste 3: Segurar o botao nao deve avancar mais de 1 estado
        // ------------------------------------------------------------------
        $display("\n=== Teste 3: Botao segurado (nao deve avancar mais de 1x) ===");
        press_button(20, 1);  // Segura o botao 1 por 20 ciclos
        check_state(1'b0, "Botao segurado 20 ciclos -> apenas test3");

        // ------------------------------------------------------------------
        // Teste 4: Reset durante operacao
        // ------------------------------------------------------------------
        $display("\n=== Teste 4: Reset durante operacao ===");
        press_button(2, 1);  // Vai para test3
        rst_n = 1'b0;
        repeat (2) @(posedge clk);
        rst_n = 1'b1;
        @(posedge clk);
        check_state(1'b0, "Reset em test3 -> volta para idle");

        $display("\n=== Simulacao concluida ===\n");
        $finish;
    end

endmodule