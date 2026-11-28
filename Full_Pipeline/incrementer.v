`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:26:52 PM
// Design Name: 
// Module Name: incrementer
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

module incrementer #(parameter WIDTH = 32)(
    input wire clk, rst,
    input wire [WIDTH-1:0] pc_in,
    output wire [WIDTH-1:0] pc_out
);

    assign pc_out = pc_in + 1'b1;

endmodule
