`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:27:29 PM
// Design Name: 
// Module Name: ifIdLatch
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


module ifIdLatch #(parameter WIDTH = 32)(
    input wire clk, rst, enable,
    input wire [WIDTH-1:0] pc_in, instr_in,
    output reg [WIDTH-1:0] pc_out, instr_out
);

    initial begin
        pc_out <= 32'b0;
        instr_out <= 32'b00000000000000000000000000100000; //NOP instruction
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_out <= 32'b0;
            instr_out <= 32'b0;
        end
        else if(enable != 0)begin
            pc_out <= pc_in;
            instr_out <= instr_in;
        end
    end

endmodule