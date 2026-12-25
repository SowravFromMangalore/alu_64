module ImmGen(
    input      [31:0] instruction,
    output reg [63:0] ImmExt
);
    wire s = instruction[31];                                   // sign bit

    always @(*) begin
        case (instruction[6:0])
            7'b0000011, 7'b0010011, 7'b0011011, 7'b1100111:     // I
                ImmExt = {{52{s}}, instruction[31:20]};
            7'b0100011:                                         // S
                ImmExt = {{52{s}}, instruction[31:25], instruction[11:7]};
            7'b1100011:                                         // B
                ImmExt = {{52{s}}, instruction[7], instruction[30:25],
                          instruction[11:8], 1'b0};
            7'b1101111:                                         // J
                ImmExt = {{44{s}}, instruction[19:12], instruction[20],
                          instruction[30:21], 1'b0};
            7'b0110111, 7'b0010111:                             // U
                ImmExt = {{32{s}}, instruction[31:12], 12'b0};
            default: ImmExt = 64'd0;
        endcase
    end
endmodule
