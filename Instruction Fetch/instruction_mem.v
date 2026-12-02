`timescale 1ns/1ps

module instruction_memory(
    input  wire [31:0] address,
    output reg  [31:0] instruction
);
    reg [31:0] mem [0:31];
    integer i;

    initial begin
        // Defaulted all entries to NOP so unused addresses won't have a waveform of XXX
        for (i = 0; i < 32; i = i + 1) begin
            mem[i] = 32'h8000_0000;
        end

        // Load initial values into $1, $2, $3
        mem[0] = 32'b100011_00000_00001_0000_0000_0000_0001; // lw $1, 1($0)  -> $1 = 1
        mem[1] = 32'b100011_00000_00010_0000_0000_0000_0010; // lw $2, 2($0)  -> $2 = 2
        mem[2] = 32'b100011_00000_00011_0000_0000_0000_0011; // lw $3, 3($0)  -> $3 = 3

        // ADD sequence (relies on forwarding)
        mem[3] = 32'b000000_00001_00010_00001_00000_100000; // add $1, $1, $2 -> 1 + 2 = 3
        mem[4] = 32'b000000_00001_00011_00001_00000_100000; // add $1, $1, $3 -> 3 + 3 = 6
        mem[5] = 32'b000000_00001_00001_00001_00000_100000; // add $1, $1, $1 -> 6 + 6 = 12
        mem[6] = 32'b000000_00001_00000_00001_00000_100000; // add $1, $1, $0 -> 12 + 0 = 12
    end

    always @(*) begin
        if (address < 32)
            instruction = mem[address];
        else
            instruction = 32'h8000_0000;
    end

endmodule
