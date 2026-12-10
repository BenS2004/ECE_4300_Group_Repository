`timescale 1ns / 1ps
`include "fetch.v"
`include "decode.v"
`include "execute.v"
`include "enable_shift_reg.v"
`include "memory.v"

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 05:40:51 PM
// Design Name: 
// Module Name: mips_pipeline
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

module mips_pipeline(
    input wire clk,
    input wire rst
);


// FETCH -> DECODE

wire [31:0] if_id_instr;
wire [31:0] if_id_npc;

// DECODE -> EXECUTE

wire [1:0] id_ex_wb;
wire [2:0] id_ex_mem;
wire [3:0] id_ex_execute;

wire [31:0] id_ex_npc;
wire [31:0] id_ex_readdat1;
wire [31:0] id_ex_readdat2;
wire [31:0] id_ex_sign_ext;

wire [4:0] id_ex_instr_bits_25_21;
wire [4:0] id_ex_instr_bits_20_16;
wire [4:0] id_ex_instr_bits_15_11;

// EXECUTE -> MEMORY

wire [1:0] ex_mem_wb;

wire branch;
wire memread;
wire memwrite;
wire zero;

wire [31:0] ex_mem_npc;
wire [31:0] alu_result;
wire [31:0] rdata2out;

wire [4:0] five_bit_muxout;

//EXECUTE -> SHIFT latch
wire enable_trigger;
wire [2:0] latch;

//MEMORY -> FETCH
wire MEM_PCSrc;

// MEMORY - WRITE BACK
wire MEM_WB_regwrite;
wire MEM_WB_memtoreg;

wire [31:0] read_data;
wire [31:0] mem_alu_result;
wire [4:0] mem_write_reg;

// WRITE BACK -> DECODE

wire [31:0] writeback_data;

//------------------------------------------------------------------


fetch fetch0(
    .clk(clk),
    .rst(rst),
    .enable(~(|latch[1:0])),
    .ex_mem_pc_src(MEM_PCSrc),
    .ex_mem_npc(ex_mem_npc),
    .if_id_instr(if_id_instr),
    .if_id_npc(if_id_npc)
);


decode decode0(
    .clk(clk),
    .rst(rst),
    .enable(~(|latch[1:0])),

    .wb_reg_write(MEM_WB_regwrite),
    .wb_write_reg_location(mem_write_reg),
    .mem_wb_write_data(writeback_data),

    .if_id_instr(if_id_instr),
    .if_id_npc(if_id_npc),

    .id_ex_wb(id_ex_wb),
    .id_ex_mem(id_ex_mem),
    .id_ex_execute(id_ex_execute),

    .id_ex_npc(id_ex_npc),
    .id_ex_readdat1(id_ex_readdat1),
    .id_ex_readdat2(id_ex_readdat2),
    .id_ex_sign_ext(id_ex_sign_ext),

    .id_ex_instr_bits_25_21(id_ex_instr_bits_25_21),
    .id_ex_instr_bits_20_16(id_ex_instr_bits_20_16),
    .id_ex_instr_bits_15_11(id_ex_instr_bits_15_11)
);

execute execute0(
    .clk(clk), .enable(~(|latch[1:0])),

    .wb_ctl(id_ex_wb),
    .m_ctl(id_ex_mem),

    .regdst(id_ex_execute[3]),
    .alusrc(id_ex_execute[0]),
    .aluop(id_ex_execute[2:1]),

    .npcout(id_ex_npc),
    .rdata1(id_ex_readdat1),
    .rdata2(id_ex_readdat2),
    .s_extendout(id_ex_sign_ext),
    .mem_wb_write_data(writeback_data),

    .instrout_2521(id_ex_instr_bits_25_21),
    .instrout_2016(id_ex_instr_bits_20_16),
    .instrout_1511(id_ex_instr_bits_15_11),

    .wb_ctlout(ex_mem_wb),
    .branch(branch),
    .memread(memread),
    .memwrite(memwrite),

    .enable_trigger(enable_trigger),
    .EX_MEM_NPC(ex_mem_npc),
    .zero(zero),

    .alu_result(alu_result),
    .rdata2out(rdata2out),
    .five_bit_muxout(five_bit_muxout)
);

enable_shift_reg shltch(.clk(clk), .trigger(enable_trigger), .latch_val(latch));


memory memory0(
    .clk(clk),
    .enable(1'b1),

    .wb_ctlout(ex_mem_wb),
    .branch(branch),
    .memread(memread),
    .memwrite(memwrite),
    .zero(zero),

    .alu_result(alu_result),
    .rdata2out(rdata2out),
    .five_bit_muxout(five_bit_muxout),

    .MEM_PCSrc(MEM_PCSrc),

    .MEM_WB_regwrite(MEM_WB_regwrite),
    .MEM_WB_memtoreg(MEM_WB_memtoreg),

    .read_data(read_data),
    .mem_alu_result(mem_alu_result),
    .mem_write_reg(mem_write_reg)
);

mux writeback_mux(
    .a_true(read_data),
    .b_false(mem_alu_result),
    .sel(MEM_WB_memtoreg),
    .y(writeback_data)
);



endmodule
