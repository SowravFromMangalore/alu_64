module top(
    input         clk,
    input         reset,
    output [31:0] instr_out,
    output [63:0] ALU_Result
);
    wire [31:0] instr_IF;
    wire [63:0] PC_IF;
    reg  [31:0] instr_ID;
    reg  [63:0] PC_ID;

    wire [63:0] imm_ID, rd1_ID, rd2_ID;
    wire [3:0]  aluc_ID;
    wire        word_ID, RegWrite_ID, ALUSrc_ID, MemRead_ID, MemWrite_ID;
    wire        Branch_ID, Jump_ID, Jalr_ID, Lui_ID, Auipc_ID;

    reg  [63:0] PC_EX, imm_EX, rd1_EX, rd2_EX;
    reg  [3:0]  aluc_EX;
    reg  [4:0]  rs1_EX, rs2_EX, rd_EX;
    reg  [2:0]  funct3_EX;
    reg         word_EX, RegWrite_EX, ALUSrc_EX, MemRead_EX, MemWrite_EX;
    reg         Branch_EX, Jump_EX, Jalr_EX, Lui_EX, Auipc_EX;

    wire [63:0] result_EX, store_EX, target_EX;
    wire        redirect, stall;
    wire [1:0]  ForwardA, ForwardB;

    reg  [63:0] result_MEM, store_MEM;
    reg  [4:0]  rd_MEM;
    reg  [2:0]  funct3_MEM;
    reg         RegWrite_MEM, MemRead_MEM, MemWrite_MEM;

    wire [63:0] mem_data, WB_data;
    reg  [63:0] result_WB, mem_WB;
    reg  [4:0]  rd_WB;
    reg         RegWrite_WB, MemtoReg_WB;

    // ---------------- IF ----------------
    IF_Stage if_stage (.clk(clk), .reset(reset), .stall(stall), .redirect(redirect),
                       .target(target_EX), .instruction(instr_IF), .PC_out(PC_IF));

    always @(posedge clk or posedge reset) begin
        if (reset)         begin instr_ID <= 32'h13;   PC_ID <= 0;     end
        else if (redirect) begin instr_ID <= 32'h13;   PC_ID <= 0;     end  // flush
        else if (!stall)   begin instr_ID <= instr_IF; PC_ID <= PC_IF; end
    end

    // ---------------- ID ----------------
    ID_Stage id_stage (
        .clk(clk), .reset(reset), .instruction(instr_ID),
        .RegWrite_WB(RegWrite_WB), .rd_WB(rd_WB), .Result_WB(WB_data),
        .ImmExt(imm_ID), .ReadData1(rd1_ID), .ReadData2(rd2_ID),
        .ALU_Control(aluc_ID), .word_op(word_ID), .RegWrite(RegWrite_ID),
        .ALUSrc(ALUSrc_ID), .MemRead(MemRead_ID), .MemWrite(MemWrite_ID),
        .Branch(Branch_ID), .Jump(Jump_ID), .Jalr(Jalr_ID), .Lui(Lui_ID),
        .Auipc(Auipc_ID));

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            {RegWrite_EX, MemRead_EX, MemWrite_EX, Branch_EX, Jump_EX} <= 0;
            {word_EX, ALUSrc_EX, Jalr_EX, Lui_EX, Auipc_EX} <= 0;
            {PC_EX, imm_EX, rd1_EX, rd2_EX} <= 0;
            {aluc_EX, rs1_EX, rs2_EX, rd_EX, funct3_EX} <= 0;
        end else begin
            if (stall || redirect)                               // bubble
                {RegWrite_EX, MemRead_EX, MemWrite_EX, Branch_EX, Jump_EX} <= 0;
            else
                {RegWrite_EX, MemRead_EX, MemWrite_EX, Branch_EX, Jump_EX} <=
                {RegWrite_ID, MemRead_ID, MemWrite_ID, Branch_ID, Jump_ID};
            {word_EX, ALUSrc_EX, Jalr_EX, Lui_EX, Auipc_EX} <=
            {word_ID, ALUSrc_ID, Jalr_ID, Lui_ID, Auipc_ID};
            PC_EX <= PC_ID;  imm_EX <= imm_ID;  rd1_EX <= rd1_ID;  rd2_EX <= rd2_ID;
            aluc_EX   <= aluc_ID;
            rs1_EX    <= instr_ID[19:15];
            rs2_EX    <= instr_ID[24:20];
            rd_EX     <= instr_ID[11:7];
            funct3_EX <= instr_ID[14:12];
        end
    end

    // ---------------- Hazards ----------------
    Hazard hazard (
        .rs1_ID(instr_ID[19:15]), .rs2_ID(instr_ID[24:20]),
        .rs1_EX(rs1_EX), .rs2_EX(rs2_EX), .rd_EX(rd_EX), .rd_MEM(rd_MEM), .rd_WB(rd_WB),
        .MemRead_EX(MemRead_EX), .RegWrite_MEM(RegWrite_MEM), .RegWrite_WB(RegWrite_WB),
        .stall(stall), .ForwardA(ForwardA), .ForwardB(ForwardB));

    // ---------------- EX ----------------
    EX_Stage ex_stage (
        .ReadData1(rd1_EX), .ReadData2(rd2_EX), .ImmExt(imm_EX), .PC_in(PC_EX),
        .ALU_Control(aluc_EX), .funct3(funct3_EX), .word_op(word_EX),
        .ALUSrc(ALUSrc_EX), .Branch(Branch_EX), .Jump(Jump_EX), .Jalr(Jalr_EX),
        .Lui(Lui_EX), .Auipc(Auipc_EX), .ForwardA(ForwardA), .ForwardB(ForwardB),
        .MEM_result(result_MEM), .WB_result(WB_data), .result(result_EX),
        .store_data(store_EX), .target(target_EX), .redirect(redirect));

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            {RegWrite_MEM, MemRead_MEM, MemWrite_MEM} <= 0;
            {result_MEM, store_MEM, rd_MEM, funct3_MEM} <= 0;
        end else begin
            {RegWrite_MEM, MemRead_MEM, MemWrite_MEM} <= {RegWrite_EX, MemRead_EX, MemWrite_EX};
            result_MEM <= result_EX;  store_MEM  <= store_EX;
            rd_MEM     <= rd_EX;      funct3_MEM <= funct3_EX;
        end
    end

    // ---------------- MEM ----------------
    MEM_Stage mem_stage (.clk(clk), .reset(reset), .MemWrite(MemWrite_MEM),
                         .MemRead(MemRead_MEM), .funct3(funct3_MEM), .addr(result_MEM),
                         .store_data(store_MEM), .Mem_Data_Out(mem_data));

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            {RegWrite_WB, MemtoReg_WB} <= 0;
            {result_WB, mem_WB, rd_WB} <= 0;
        end else begin
            RegWrite_WB <= RegWrite_MEM;  MemtoReg_WB <= MemRead_MEM;
            result_WB   <= result_MEM;    mem_WB      <= mem_data;
            rd_WB       <= rd_MEM;
        end
    end

    // ---------------- WB ----------------
    WB_Stage wb_stage (.ALU_result(result_WB), .Mem_Data(mem_WB),
                       .MemtoReg(MemtoReg_WB), .WriteBack_Data(WB_data));

    assign instr_out  = instr_IF;
    assign ALU_Result = result_EX;
endmodule
