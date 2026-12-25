module ALU_Unit(
    input      [63:0] A, B,
    input      [3:0]  ALU_Control,
    input             word_op,
    output     [63:0] ALU_Result
);
    reg  [63:0] r;
    wire [5:0]  shamt = word_op ? {1'b0, B[4:0]} : B[5:0];
    // word right shifts must look only at the lower 32 bits
    wire [63:0] A_zero = word_op ? {32'd0, A[31:0]} : A;
    wire [63:0] A_sign = word_op ? {{32{A[31]}}, A[31:0]} : A;

    always @(*) begin
        case (ALU_Control)
            4'b0000: r = A & B;
            4'b0001: r = A | B;
            4'b0010: r = A + B;
            4'b0011: r = A ^ B;
            4'b0100: r = A << shamt;
            4'b0101: r = A_zero >> shamt;
            4'b0110: r = A - B;
            4'b0111: r = $signed(A_sign) >>> shamt;
            4'b1000: r = {63'd0, $signed(A) < $signed(B)};
            4'b1001: r = {63'd0, A < B};
            default: r = 64'd0;
        endcase
    end

    assign ALU_Result = word_op ? {{32{r[31]}}, r[31:0]} : r;
endmodule
