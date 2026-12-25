module tb_top;
    reg clk = 0, reset = 1;
    wire [31:0] instr;
    wire [63:0] result;
    integer errors = 0, i;

    top dut (.clk(clk), .reset(reset), .instr_out(instr), .ALU_Result(result));
    always #5 clk = ~clk;

    task check(input integer r, input [63:0] exp);
        if (dut.id_stage.reg_file.Registers[r] !== exp) begin
            errors = errors + 1;
            $display("FAIL x%0d = %h, expected %h", r,
                     dut.id_stage.reg_file.Registers[r], exp);
        end else
            $display("PASS x%0d = %h", r, exp);
    endtask

    task run;
        begin
            reset = 1;
            repeat (2) @(negedge clk);
            reset = 0;
            repeat (100) @(posedge clk);
            #1;
        end
    endtask

    initial begin
        // Test 1: the program in Instruction_Mem.v
        run;
        check(1, 'hc0);     check(2, 'h1000);   check(3, 'h20c4);   check(8, 6);
        check(9, 1);        check(10, 'hbc);    check(11, 6);       check(13, 8);
        check(17, 4);       check(18, 4);       check(19, 'h40);    check(22, 6);
        check(23, 2);       check(24, 'h10);    check(27, 8);       check(28, 'h40);

        // Test 2: forwarding, load-use stall and branch flush
        for (i = 0; i < 64; i = i + 1)
            dut.if_stage.Inst_Mem.memory[i] = 32'h00000013;
        dut.if_stage.Inst_Mem.memory[0] = 32'h002081B3;  // add  x3,x1,x2
        dut.if_stage.Inst_Mem.memory[1] = 32'h40218233;  // sub  x4,x3,x2
        dut.if_stage.Inst_Mem.memory[2] = 32'h00403423;  // sd   x4,8(x0)
        dut.if_stage.Inst_Mem.memory[3] = 32'h00803283;  // ld   x5,8(x0)
        dut.if_stage.Inst_Mem.memory[4] = 32'h00128333;  // add  x6,x5,x1
        dut.if_stage.Inst_Mem.memory[5] = 32'h00630463;  // beq  x6,x6,+8
        dut.if_stage.Inst_Mem.memory[6] = 32'h06300393;  // addi x7,x0,99 (skipped)
        dut.if_stage.Inst_Mem.memory[7] = 32'hFFF00413;  // addi x8,x0,-1
        run;
        check(3, 6);        check(4, 4);        check(5, 4);        check(6, 8);
        check(7, 4);        check(8, {64{1'b1}});

        $display("Errors = %0d", errors);
        $finish;
    end
endmodule
