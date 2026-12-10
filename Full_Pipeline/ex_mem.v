`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:45:37 PM
// Design Name: 
// Module Name: ex_mem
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


//`timescale 1ns / 1ps
/*
This is the latch that receives signals form all the modules of the execute stage. Its outputs go to MEM/WB and FETCH.
*/
module ex_mem(
input wire aluzero, clk, enable,    
input wire [1:0] ctlwb_out, 
input wire [2:0] ctlm_out,
input wire [4:0] muxout,
input wire [31:0] adder_out, aluout, readdat2, 
output reg [1:0] wb_ctlout,
output reg zero, branch, memread, memwrite, //output of M control line from ID/EX latch
output reg [31:0] add_result, alu_result, rdata2out,
output reg [4:0] five_bit_muxout

    );

initial begin
wb_ctlout <= 2'b10; 
branch <= 1'b0; memread <= 1'b0; memwrite <= 1'b0;
add_result <= 32'b0;
zero <= 1'b1;
alu_result <= 32'h0; rdata2out <= 32'h0;
five_bit_muxout <= 5'b0;
end


always @(posedge clk) begin
//#1 //Update Delay
    if(enable != 0)begin
        wb_ctlout <= ctlwb_out;
        branch <= ctlm_out[2];    
        memread <= ctlm_out[1];       
        memwrite <= ctlm_out[0];     
                                                    
        add_result <= adder_out;   
        zero <= aluzero;
        alu_result <= aluout;
        rdata2out <= readdat2;
        five_bit_muxout <= muxout;
    end
end
endmodule // ex_mem