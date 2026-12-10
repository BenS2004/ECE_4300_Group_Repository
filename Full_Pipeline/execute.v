`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:46:50 PM
// Design Name: 
// Module Name: execute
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
Execute Stage: This uses the outputs of Fetch and Decode Stages as well as combining the modules: adder, bottom_mux(5-bit), alu_control, alu, top_mux (32-bit),
and ex_mem.
*/

/*`include "ECE_4300_execute/adder.v"
`include "ECE_4300_execute/alu_control.v"
`include "ECE_4300_execute/alu.v"
`include "ECE_4300_execute/bottom_mux.v"
`include "ECE_4300_execute/top_mux.v"
`include "ECE_4300_execute/ex_mem.v"*/

`include "adder.v"
`include "alu.v"
`include "alu_control.v"
`include "top_mux.v"
`include "bottom_mux.v"
`include "ex_mem.v"
`include "subtractor.v"
`include "check_zero.v"
`include "alu_opperand_mux.v"
`include "rs_enable_gate.v"
`include "rt_enable_gate.v"

module execute(
input wire clk, enable,
input wire [1:0] wb_ctl,  //11 inputs, based off of outputs of ID/EX latch (Lab 2-2)
input wire [2:0] m_ctl,
input wire regdst, alusrc,
input wire [1:0] aluop, 
input wire [31:0] npcout, rdata1, rdata2, s_extendout, mem_wb_write_data,
input wire [4:0] instrout_2521, instrout_2016, instrout_1511, 
output wire [1:0] wb_ctlout, //9 total outputs from EX/MEM latch
output wire branch, memread, memwrite,
output wire [31:0] EX_MEM_NPC,
output wire zero, enable_trigger,
output wire [31:0] alu_result, rdata2out,
output wire [4:0] five_bit_muxout
);
// signals
wire [31:0] adder_out, b, aluout, alusrc_one, alusrc_two;//internal wires to connect internal EXECUTE components together
wire [4:0] muxout;
wire [2:0] control;
wire aluzero, zero_check_one, zero_check_two, rs_enable_trigger, rt_enable_trigger;
wire [5:0] sub_out_one, sub_out_two;

adder adder3(.add_in1(npcout), .add_in2(s_extendout), .add_out(adder_out));

subtractor sub1(.src(instrout_2521), .prev_dst(five_bit_muxout), .sub_result(sub_out_one));

subtractor sub2(.src(instrout_2016), .prev_dst(five_bit_muxout), .sub_result(sub_out_two));

check_zero #(6) zero1(
    .prev_dst(sub_out_one),
    .src(6'b0),
    .zero_result(zero_check_one)
);

check_zero #(6) zero2(
    .prev_dst(sub_out_two),
    .src(6'b0),
    .zero_result(zero_check_two)
);
alu_opperand_mux rs_mux(.opperand_src_reg(rdata1), .opperand_src_alu(alu_result),
.opperand_src_mem(mem_wb_write_data), .result_opperand(alusrc_one),
.check_zero(zero_check_one), .mem_read(m_ctl[1]));

alu_opperand_mux rt_mux(.opperand_src_reg(rdata2), .opperand_src_alu(alu_result),
.opperand_src_mem(mem_wb_write_data), .result_opperand(alusrc_two),
.check_zero(zero_check_two), .mem_read(m_ctl[1]));

rs_enable_gate rs_gate(.check_zero(zero_check_one), .mem_read(m_ctl[1]), 
.enable_trigger(rs_enable_trigger));

rt_enable_gate rt_gate(.check_zero(zero_check_two), .mem_read(m_ctl[1]),
.alu_src(alusrc), .enable_trigger(rt_enable_trigger));

assign enable_trigger = rs_enable_trigger | rt_enable_trigger;

bottom_mux bottom_mux3(.a(instrout_1511),  //in case of error, check this
.b(instrout_2016), .sel(regdst),.y(muxout)); 

alu_control alu_control3(.funct(s_extendout[5:0]), .aluop(aluop), .select(control));

alu alu3(.a(alusrc_one), .b(b), // b <= output of top_mux
.control(control), .result(aluout), .zero(aluzero));

top_mux top_mux3( .y(b), // output of mux is 32 bit "b" wire
.a(s_extendout), .b(alusrc_two), // input a = 1'b1, b = 1'b0
.alusrc(alusrc));

ex_mem ex_mem3( .clk(clk), .enable(enable),
.ctlwb_out(wb_ctl), // inputs, which should stem from intermediate modules 
.ctlm_out(m_ctl), .adder_out(adder_out), .aluzero(aluzero), .aluout(aluout), 
.readdat2(rdata2), .muxout(muxout),  .wb_ctlout(wb_ctlout), // outputs going to FETCH or MEM/WB
.branch(branch),  .memread(memread), .memwrite(memwrite), .add_result(EX_MEM_NPC),
.zero(zero), .alu_result(alu_result), .rdata2out(rdata2out), .five_bit_muxout(five_bit_muxout));
    
endmodule // IEXECUTE
