`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:28:20 PM
// Design Name: 
// Module Name: fetch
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

/*`include "ECE_4300_fetch/pc.v"
`include "ECE_4300_fetch/ifIdLatch.v"
`include "ECE_4300_fetch/incrementer.v"
`include "ECE_4300_fetch/mux.v"
`include "ECE_4300_fetch/instrMem.v" */

/*`include "pc.v"
`include "ifIdLatch.v"
`include "incrementer.v"
`include "mux.v"
`include "instrMem.v" */

module fetch(
    input wire clk, rst, ex_mem_pc_src, enable,
    input wire [31:0] ex_mem_npc,
    output wire [31:0] if_id_instr,
    output wire [31:0] if_id_npc
);

//internal
wire [31:0] pc_out, pc_mux, next_pc, instr_data, mem_addr;

mux m0 (.y(pc_mux), .a_true(ex_mem_npc), .b_false(next_pc), .sel(ex_mem_pc_src));

pc pc0(
    .enable(enable)
    .pc_in(pc_mux),
    .pc_out(pc_out),
    .clk(clk),
    .rst(rst)
);

incrementer in0(.rst(rst), .pc_in(pc_out), .pc_out(next_pc));

instrMem inMem0(.rst(rst), .addr(pc_out), .data(instr_data));

ifIdLatch ifIdLatch0(.clk(clk), .enable(enable), .rst(rst), .pc_in(next_pc), .instr_in(instr_data), .pc_out(if_id_npc), .instr_out(if_id_instr));

endmodule
