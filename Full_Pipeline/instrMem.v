`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:26:03 PM
// Design Name: 
// Module Name: instrMem
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module instrMem #(parameter WIDTH = 32, parameter DEPTH = 256)(
    input wire rst,
    input wire [WIDTH-1:0] addr,
    output reg [WIDTH-1:0] data
);

    reg [WIDTH-1:0] instructions [0:DEPTH-1];

    initial begin
        //$readmemb("instr.mem", instructions);
        $readmemb("optimization_instr.mem", instructions);
    end

    always @(*) begin
        data = instructions[addr];
    end

endmodule
