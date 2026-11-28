`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 03:05:02 PM
// Design Name: 
// Module Name: mips_pipeline_tb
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



`timescale 1ns / 1ps

module mips_pipeline_tb;

    reg clk;
    reg rst;

    // Instantiate the processor
    mips_pipeline uut (
        .clk(clk),
        .rst(rst)
    );

    // Generate a 10 ns clock period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Reset and simulation duration
    initial begin
        rst = 1'b1;

        #10;
        rst = 1'b0;

        // Finish simulation at 1000 ns total
        #990;
        $finish;
    end

endmodule

