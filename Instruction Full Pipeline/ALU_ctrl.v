`timescale 1ns / 1ps

module ALU_ctrl(
    input wire clk,
    input wire rst,
    input wire [5:0] opcode,
    
    output reg [1:0] wb,    //WB - Write Back
    output reg [2:0] mem,    //M - Memory
    output reg [3:0] ex     //EX - Execute ALU Op, ALU Src, RegDst
    );

parameter RTYPE = 6'b000000;
parameter LW  = 6'b100011;
parameter SW  = 6'b101011;
parameter BEQ = 6'b000100;
parameter NOP = 6'b100000;

initial begin
    wb = 2'b0;
    mem = 3'b0;
    ex = 4'b0;
end

always @(*) begin
    if(rst) begin
        wb <= 2'b0;
        mem <= 3'b0;
        ex <= 4'b0;
    end
    
    else begin
    case(opcode)
        RTYPE: begin
            wb  <= 2'b10;
            mem <= 3'b000;
            ex  <= 4'b1010;
        end
        
        LW: begin
            wb  <= 2'b11;
            mem <= 3'b010;
            ex  <= 4'b0100;
        end
        
        SW: begin
            wb  <= 2'b00;
            mem <= 3'b001;
            ex  <= 4'b0100;
        
        end
        
        BEQ: begin
            wb  <= 2'b00;
            mem <= 3'b100;
            ex  <= 4'b0001;
        end
        
        NOP: begin
            wb  <= 2'b0;
            mem <= 3'b0;
            ex  <= 4'b0;
        end
        
        default: begin //NOP
            $display ("Opcode not recognized.");
                wb  <= 2'b0;
                mem <= 3'b0;
                ex  <= 4'b0;
        end
     endcase
   end
 end
    
endmodule