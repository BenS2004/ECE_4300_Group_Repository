`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:37:02 PM
// Design Name: 
// Module Name: regfile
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


module regfile #(parameter WIDTH = 32, parameter DEPTH = 32)(
    input wire clk, rst, regwrite,
    input wire [4:0] rs, rt, rd,
    input wire [WIDTH-1:0] writedata,
    output wire [WIDTH-1:0] A_readdat1, B_readdat2
);

    reg [WIDTH-1:0] registers [DEPTH-1:0];

    assign A_readdat1 = registers[rs];
    assign B_readdat2 = registers[rt];

    integer i;

    // Initialize all registers to zero
    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            registers[i] = 0;
    end

    // Reset all registers to zero
    always @(posedge rst) begin
        for (i = 0; i < DEPTH; i = i + 1)
            registers[i] <= 0;
    end

    // Register Write
    always @(posedge clk) begin
        if (!rst && regwrite && rd != 0)
            registers[rd] <= writedata;

        registers[0] <= 0;
    end

endmodule