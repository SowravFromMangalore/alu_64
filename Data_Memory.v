module Data_Memory(                              // 512 bytes, little-endian
    input             clk, reset, MemWrite, MemRead,
    input      [2:0]  funct3,
    input      [63:0] addr, write_data,
    output reg [63:0] read_data
);
    reg [7:0] mem [0:511];
    integer k;
    wire [8:0] a = addr[8:0];
    // eight bytes starting at the address (index wraps at 511)
    wire [8:0] a1 = a + 9'd1, a2 = a + 9'd2, a3 = a + 9'd3, a4 = a + 9'd4,
               a5 = a + 9'd5, a6 = a + 9'd6, a7 = a + 9'd7;
    wire [63:0] d = {mem[a7], mem[a6], mem[a5], mem[a4], mem[a3], mem[a2], mem[a1], mem[a]};

    always @(posedge clk or posedge reset) begin
        if (reset)
            for (k = 0; k < 512; k = k + 1) mem[k] <= 8'd0;
        else if (MemWrite) begin
            mem[a] <= write_data[7:0];                           // sb
            if (funct3[1:0] >= 2'd1) mem[a1] <= write_data[15:8];  // sh
            if (funct3[1:0] >= 2'd2) begin                       // sw
                mem[a2] <= write_data[23:16];
                mem[a3] <= write_data[31:24];
            end
            if (funct3[1:0] == 2'd3) begin                       // sd
                mem[a4] <= write_data[39:32];
                mem[a5] <= write_data[47:40];
                mem[a6] <= write_data[55:48];
                mem[a7] <= write_data[63:56];
            end
        end
    end

    // combinational read, then sign or zero extend
    always @* begin
        read_data = 64'd0;
        if (MemRead)
            case (funct3)
                3'b000: read_data = {{56{d[7]}},  d[7:0]};       // lb
                3'b001: read_data = {{48{d[15]}}, d[15:0]};      // lh
                3'b010: read_data = {{32{d[31]}}, d[31:0]};      // lw
                3'b011: read_data = d;                           // ld
                3'b100: read_data = {56'd0, d[7:0]};             // lbu
                3'b101: read_data = {48'd0, d[15:0]};            // lhu
                3'b110: read_data = {32'd0, d[31:0]};            // lwu
                default: read_data = 64'd0;
            endcase
    end
endmodule
