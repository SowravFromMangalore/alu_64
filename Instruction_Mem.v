module Instruction_Mem (
    input  wire [63:0] addr,
    output wire [31:0] instruction
);

    reg [31:0] memory [0:63];

    // PC/4 selects the word; addresses past the program return NOP
    assign instruction = (addr[63:8] == 0) ? memory[addr[7:2]] : 32'h00000013;

    initial begin
        // R-type Instructions
        memory[0]  = {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}; // add x3, x1, x2
        memory[1]  = {7'b0100000, 5'd2, 5'd1, 3'b000, 5'd4, 7'b0110011}; // sub x4, x1, x2
        memory[2]  = {7'b0000000, 5'd2, 5'd1, 3'b001, 5'd5, 7'b0110011}; // sll x5, x1, x2
        memory[3]  = {7'b0000000, 5'd2, 5'd1, 3'b010, 5'd6, 7'b0110011}; // slt x6, x1, x2
        memory[4]  = {7'b0000000, 5'd2, 5'd1, 3'b011, 5'd7, 7'b0110011}; // sltu x7, x1, x2
        memory[5]  = {7'b0000000, 5'd2, 5'd1, 3'b100, 5'd8, 7'b0110011}; // xor x8, x1, x2
        memory[6]  = {7'b0000000, 5'd2, 5'd1, 3'b101, 5'd9, 7'b0110011}; // srl x9, x1, x2
        memory[7]  = {7'b0100000, 5'd2, 5'd1, 3'b101, 5'd10, 7'b0110011}; // sra x10, x1, x2
        memory[8]  = {7'b0000000, 5'd2, 5'd1, 3'b110, 5'd11, 7'b0110011}; // or x11, x1, x2
        memory[9]  = {7'b0000000, 5'd2, 5'd1, 3'b111, 5'd12, 7'b0110011}; // and x12, x1, x2

        // I-type Instructions
        memory[10] = {12'd4, 5'd1, 3'b000, 5'd13, 7'b0010011}; // addi x13, x1, 4
        memory[11] = {12'd4, 5'd1, 3'b010, 5'd14, 7'b0010011}; // slti x14, x1, 4
        memory[12] = {12'd4, 5'd1, 3'b011, 5'd15, 7'b0010011}; // sltiu x15, x1, 4
        memory[13] = {12'd4, 5'd1, 3'b100, 5'd16, 7'b0010011}; // xori x16, x1, 4
        memory[14] = {12'd4, 5'd1, 3'b110, 5'd17, 7'b0010011}; // ori x17, x1, 4
        memory[15] = {12'd4, 5'd1, 3'b111, 5'd18, 7'b0010011}; // andi x18, x1, 4
        memory[16] = {7'b0000000, 5'd4, 5'd1, 3'b001, 5'd19, 7'b0010011}; // slli x19, x1, 4
        memory[17] = {7'b0000000, 5'd4, 5'd1, 3'b101, 5'd20, 7'b0010011}; // srli x20, x1, 4
        memory[18] = {7'b0100000, 5'd4, 5'd1, 3'b101, 5'd21, 7'b0010011}; // srai x21, x1, 4

        // Word Arithmetic (RV64)
        memory[19] = {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd22, 7'b0111011}; // addw x22, x1, x2
        memory[20] = {7'b0100000, 5'd2, 5'd1, 3'b000, 5'd23, 7'b0111011}; // subw x23, x1, x2
        memory[21] = {7'b0000000, 5'd2, 5'd1, 3'b001, 5'd24, 7'b0111011}; // sllw x24, x1, x2
        memory[22] = {7'b0000000, 5'd2, 5'd1, 3'b101, 5'd25, 7'b0111011}; // srlw x25, x1, x2
        memory[23] = {7'b0100000, 5'd2, 5'd1, 3'b101, 5'd26, 7'b0111011}; // sraw x26, x1, x2
        memory[24] = {12'd4, 5'd1, 3'b000, 5'd27, 7'b0011011}; // addiw x27, x1, 4
        memory[25] = {7'b0000000, 5'd4, 5'd1, 3'b001, 5'd28, 7'b0011011}; // slliw x28, x1, 4
        memory[26] = {7'b0000000, 5'd4, 5'd1, 3'b101, 5'd29, 7'b0011011}; // srliw x29, x1, 4
        memory[27] = {7'b0100000, 5'd4, 5'd1, 3'b101, 5'd30, 7'b0011011}; // sraiw x30, x1, 4

        // Load Instructions
        memory[28] = {12'd4, 5'd1, 3'b000, 5'd31, 7'b0000011}; // lb x31, 4(x1)
        memory[29] = {12'd8, 5'd1, 3'b001, 5'd1, 7'b0000011}; // lh x1, 8(x1)
        memory[30] = {12'd12,5'd1, 3'b010, 5'd2, 7'b0000011}; // lw x2, 12(x1)
        memory[31] = {12'd16,5'd1, 3'b011, 5'd3, 7'b0000011}; // ld x3, 16(x1)
        memory[32] = {12'd20,5'd1, 3'b100, 5'd4, 7'b0000011}; // lbu x4, 20(x1)
        memory[33] = {12'd24,5'd1, 3'b101, 5'd5, 7'b0000011}; // lhu x5, 24(x1)
        memory[34] = {12'd28,5'd1, 3'b110, 5'd6, 7'b0000011}; // lwu x6, 28(x1)

        // Store Instructions
        memory[35] = {7'b0000000, 5'd7, 5'd1, 3'b000, 5'd0, 7'b0100011}; // sb x7, 0(x1)
        memory[36] = {7'b0000000, 5'd8, 5'd1, 3'b001, 5'd2, 7'b0100011}; // sh x8, 2(x1)
        memory[37] = {7'b0000000, 5'd9, 5'd1, 3'b010, 5'd4, 7'b0100011}; // sw x9, 4(x1)
        memory[38] = {7'b0000000, 5'd10,5'd1, 3'b011, 5'd6, 7'b0100011}; // sd x10, 6(x1)

        // Branch Instructions
        memory[39] = {7'b0000000, 5'd2, 5'd1, 3'b000, 5'b00100, 7'b1100011}; // beq x1, x2, +4
        memory[40] = {7'b0000000, 5'd2, 5'd1, 3'b001, 5'b00100, 7'b1100011}; // bne x1, x2, +4
        memory[41] = {7'b0000000, 5'd2, 5'd1, 3'b100, 5'b00100, 7'b1100011}; // blt x1, x2, +4
        memory[42] = {7'b0000000, 5'd2, 5'd1, 3'b101, 5'b00100, 7'b1100011}; // bge x1, x2, +4
        memory[43] = {7'b0000000, 5'd2, 5'd1, 3'b110, 5'b00100, 7'b1100011}; // bltu x1, x2, +4
        memory[44] = {7'b0000000, 5'd2, 5'd1, 3'b111, 5'b00100, 7'b1100011}; // bgeu x1, x2, +4

        // Jumps and System Instructions
        memory[45] = 32'b00000000000000000000000000010111; // auipc x0, 0
        memory[46] = {12'd188, 5'd0, 3'b000, 5'd10, 7'b1100111};  // jalr x10, 188(x0)
        memory[47] = 32'h004000EF;                                 // jal x1, +4

        // Upper Immediate Instructions
        memory[48] = {20'd1, 5'd2, 7'b0110111}; // lui x2, 0x1
        memory[49] = {20'd2, 5'd3, 7'b0010111}; // auipc x3, 0x2

        // System Instructions
        memory[50] = 32'b00000000000000000000000001110011; // ecall
        memory[51] = 32'b00000000000100000000000001110011; // ebreak

        // RV64D Floating Point (Pseudo Encoded)
        memory[52] = 32'h20000053; // fadd.d f0, f1, f2
        memory[53] = 32'h20001053; // fsub.d f0, f1, f2
        memory[54] = 32'h20002053; // fmul.d f0, f1, f2
        memory[55] = 32'h20003053; // fdiv.d f0, f1, f2
        memory[56] = 32'hc2200053; // fcvt.d.w f0, x0
        memory[57] = 32'hd2000053; // fcvt.w.d x0, f0
        memory[58] = 32'h20004053; // fsgnj.d f0, f1, f2
        memory[59] = 32'h20005053; // fsgnjn.d f0, f1, f2
        memory[60] = 32'h20006053; // fsgnjx.d f0, f1, f2
        memory[61] = 32'h2000a053; // feq.d x0, f1, f2
        memory[62] = 32'h2000b053; // flt.d x0, f1, f2
        memory[63] = 32'h2000c053; // fle.d x0, f1, f2
    end
endmodule
