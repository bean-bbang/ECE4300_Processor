`timescale 1ns/1ps

module top_ifetch(
    input wire clk,
    input wire rst,
    input wire stall, // 1 = hold PC and IF/ID for 1 cycle
    input wire EX_MEM_PCSrc,
    input wire [31:0] EX_MEM_NPC,  //Execute Memory Next PC
    output wire [31:0] IF_ID_instr,
    output wire [31:0] IF_ID_npc
    
);

wire [31:0] pc_current;     //current Program Counter addr
wire [31:0] pc_plus1;       //pc_current+1
wire [31:0] pc_next;        //outputs either adder or PC from EXMem 
wire [31:0] instruction;    //word from instrn_mem

wire [31:0] pc_in_mux      = stall ? pc_current  : pc_next;
wire [31:0] instr_latch_in = stall ? IF_ID_instr : instruction;
wire [31:0] npc_latch_in   = stall ? IF_ID_npc   : pc_plus1;

adder pc_adder(     //increments by 1
    .pc_in(pc_current),
    .pc_next(pc_plus1)
);

mux2x1 PC_MUX(
    .a(pc_plus1),
    .b(EX_MEM_NPC),
    .sel(EX_MEM_PCSrc),
    .mux_out(pc_next)
);

program_counter PC(
    .clk(clk),
    .rst(rst),
    .mux(pc_in_mux),    //was .mux(pc_next),
    .pc_out(pc_current)

);

//Instruction fetch
instruction_memory I_MEM(
    .address(pc_current),
    .instruction(instruction)
);

d_latch #(.WIDTH(32), .RESET_VAL(32'h8000_0000)) INSTR_LATCH(
    .CLK(clk),
    .D(instr_latch_in),
    .Q(IF_ID_instr)
    
);

d_latch #(.WIDTH(32), .RESET_VAL(32'h8000_0000)) NPC_LATCH(
    .CLK(clk),
    .D(npc_latch_in),
    .Q(IF_ID_npc)
    
);
endmodule
