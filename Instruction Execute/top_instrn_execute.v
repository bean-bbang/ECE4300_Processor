`timescale 1ns/1ps

module top_instrn_execute(
    input         clk,
    input         rst,
    input  [31:0] NPC,              // holds next instruction addr
    input  [31:0] readdata1,        // register data for rs
    input  [31:0] readdata2,        // register data for rt
    input  [31:0] sign_extend,      // sign-extended immediate
    input  [4:0]  id_ex_rs,         // source register rs
    input  [4:0]  instr_2016,       // rt (dest for I-type lw/addi)
    input  [4:0]  instr_1511,       // rd (dest for R-type add/sub/)
    input         RegDst,
    input  [1:0]  wb_in,
    input  [2:0]  m_in,
    input  [1:0]  ALU_Op,
    input         ALU_Src,

    // Forwarding inputs from EX/MEM and MEM/WB
    input         ex_mem_reg_write,
    input  [4:0]  ex_mem_rd,
    input  [31:0] ex_mem_alu_result,
    input         mem_wb_reg_write,
    input  [4:0]  mem_wb_rd,
    input  [31:0] mem_wb_write_data,

    output [1:0]  wb_out,
    output [2:0]  m_out,
    output [31:0] npc_out,
    output [31:0] alu_result,
    output        zero,
    output [31:0] readdata2_ex_mem,
    output [4:0]  mux_5b_out
);

    wire [4:0]  mux5_out;
    wire [2:0]  ctrlALU_out;
    wire [31:0] mux_to_alu;
    wire        alu_zero;
    wire [31:0] adder_out;
    wire [31:0] alu_out;

    reg  [1:0]  forward_a;
    reg  [1:0]  forward_b;
    wire [31:0] alu_a_in;
    wire [31:0] alu_b_reg_in;

    // Forwarding control logic (EX/MEM has priority over MEM/WB)
    always @(*) begin
        forward_a = 2'b00;
        forward_b = 2'b00;

        if (ex_mem_reg_write && (ex_mem_rd != 5'd0) && (ex_mem_rd == id_ex_rs))
            forward_a = 2'b10;
        else if (mem_wb_reg_write && (mem_wb_rd != 5'd0) && (mem_wb_rd == id_ex_rs))
            forward_a = 2'b01;

        if (ex_mem_reg_write && (ex_mem_rd != 5'd0) && (ex_mem_rd == instr_2016))
            forward_b = 2'b10;
        else if (mem_wb_reg_write && (mem_wb_rd != 5'd0) && (mem_wb_rd == instr_2016))
            forward_b = 2'b01;
    end

    assign alu_a_in     = (forward_a == 2'b10) ? ex_mem_alu_result :
                          (forward_a == 2'b01) ? mem_wb_write_data :
                                                 readdata1;

    assign alu_b_reg_in = (forward_b == 2'b10) ? ex_mem_alu_result :
                          (forward_b == 2'b01) ? mem_wb_write_data :
                                                 readdata2;

    adder_32b addr(
        .NPC(NPC),
        .sign_extend(sign_extend),
        .adder_out(adder_out)
    );

    mux2x1 u_mux(
        .a(alu_b_reg_in),
        .b(sign_extend),
        .sel(ALU_Src),
        .mux_out(mux_to_alu)
    );

    reg [2:0] alu_sel_r;

    always @(*) begin
        case (ALU_Op)
            2'b00:   alu_sel_r = 3'b010; // LW / SW address calculation -> ADD
            2'b01:   alu_sel_r = 3'b110; // BEQ comparison -> SUB
            2'b10: begin                 // R-type funct decode
                case (sign_extend[5:0])
                    6'b100000: alu_sel_r = 3'b010; // ADD
                    6'b100010: alu_sel_r = 3'b110; // SUB
                    6'b100100: alu_sel_r = 3'b000; // AND
                    6'b100101: alu_sel_r = 3'b001; // OR
                    6'b101010: alu_sel_r = 3'b111; // SLT
                    default:   alu_sel_r = 3'b010;
                endcase
            end
            default: alu_sel_r = 3'b010;
        endcase
    end

    assign ctrlALU_out = alu_sel_r;

    ALU ALU(
        .a(alu_a_in),
        .b(mux_to_alu),
        .sel(ctrlALU_out),
        .mux_out(alu_out),
        .zero(alu_zero)
    );

    mux2x1 instr_X_mux(
        .a(instr_2016),
        .b(instr_1511),
        .sel(RegDst),
        .mux_out(mux5_out)
    );

    ex_mem_latch latch(
        .clk(clk),
        .rst(rst),
        .wb_in(wb_in),
        .m_in(m_in),
        .add_result_in(adder_out),
        .alu_result_in(alu_out),
        .readdata2_in(alu_b_reg_in),
        .mux_5b_in(mux5_out),
        .zero_in(alu_zero),
        .zero(zero),
        .wb_out(wb_out),
        .m_out(m_out),
        .add_result(npc_out),
        .alu_result(alu_result),
        .readdata2(readdata2_ex_mem),
        .mux_5b_out(mux_5b_out)
    );

endmodule
