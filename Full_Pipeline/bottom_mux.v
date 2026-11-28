`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:44:34 PM
// Design Name: 
// Module Name: bottom_mux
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


//If the input information does not correspond to any valid instruction,
//aluop = 2'b11 which sets control = ALUx = 3'b011 
//and ALU output is 32 x's
//Bottom Mux (5 bit)
//`timescale 1ns / 1ps
/*
Implements a multiplexer that selects from two inputs (5 bits), a and b, based 
on the sel input. 
Its inputs are instrout_1511 and instrout_2016 from ID/EX latch, and regdst.
The output is muxout, which is sent to EX/MEM latch. 
*/
module bottom_mux #(parameter BITS = 32)(
output wire [4:0] y, //[BITS-1:0] y, Output of Multiplexer
input wire [4:0] a, //[BITS-1:0] a, Input 1 of Multiplexer 
input wire [4:0] b, // Input 0 of Multiplexer
input wire sel // Select Input
   );
   
   assign y = sel ? a : b;
endmodule // mux