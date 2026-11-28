`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:24:33 PM
// Design Name: 
// Module Name: mux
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

module mux #(parameter WIDTH = 32)(
    input wire[WIDTH - 1:0] a_true, b_false,
    input wire sel,
    output wire[WIDTH - 1:0] y
);

assign y = (a_true & {WIDTH{sel}}) | (b_false & {WIDTH{~sel}});

endmodule
