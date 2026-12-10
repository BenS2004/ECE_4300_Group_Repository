`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:55:59 PM
// Design Name: 
// Module Name: mem_wb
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


/* This is the latch that receives signals form all the modules of the memory stage. Its outputs go to mux of WRITE-BACK Stage and FETCH.
*/
module mem_wb(
input wire clk, enable,
input wire [1:0] control_wb_in,
input wire [31:0] read_data_in, alu_result_in,
input wire [4:0] write_reg_in,
output reg regwrite, memtoreg, //1 bit wire
output reg [31:0] read_data, mem_alu_result,
output reg [4:0] mem_write_reg
    );
initial begin
    regwrite <= 1'b1;
    memtoreg <= 1'b0;
    read_data <= 32'h0;
    mem_alu_result <= 32'h0;
    mem_write_reg <= 5'b0;
//finish this thread
end

always@(posedge clk) begin
    if(enable != 0) begin
        regwrite <= control_wb_in[1]; // refer to Lab 2-2 Figure 2.2
        memtoreg <= control_wb_in[0];
        read_data <= read_data_in;
        mem_alu_result <= alu_result_in;
        mem_write_reg <= write_reg_in;
    end
end
endmodule // mem_wb