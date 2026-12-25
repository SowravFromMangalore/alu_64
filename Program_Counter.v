module Program_Counter(
    input             clk, reset,
    input      [63:0] PC_in,
    output reg [63:0] PC_out
);
    always @(posedge clk or posedge reset)
        if (reset) PC_out <= 64'd0;
        else       PC_out <= PC_in;
endmodule
