`timescale 1ns/1ps

`include "fetch.v"
`include "decode.v"
`include "execute.v"
`include "enable_shift_reg.v"
`include "memory.v"

module optimization_tb;

reg clk, rst;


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
wire [1:0] latch;


// MEMORY - WRITE BACK

wire MEM_PCSrc;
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
    .enable(~latch[0]),
    .ex_mem_pc_src(MEM_PCSrc),
    .ex_mem_npc(ex_mem_npc),
    .if_id_instr(if_id_instr),
    .if_id_npc(if_id_npc)
);

decode decode0(
    .clk(clk),
    .rst(rst),
    .enable(~latch[0]),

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
    .clk(clk), .enable(~latch[0]),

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
    .enable(~latch[1]),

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

integer i;

initial forever #5 clk = ~clk;

initial begin
    $dumpfile("OptimizationTestBenchWaveForm");
    $dumpvars(0, optimization_tb);
    clk = 0;
    rst = 1;
    i = 0;
    #10;
    rst = 0;
    for(i = 0; i < 20; i = i + 1)begin
        $display("i = %d --------", i);
        $display("FETCH -> DECODE");
        $display("if_id_instr: %b, if_id_npc: %b", if_id_instr, if_id_npc);
        $display("DECODE -> EXECUTE");
        $display("id_ex_wb: %b, id_ex_mem: %b, id_ex_execute: %b", id_ex_wb, id_ex_mem, id_ex_execute);
        $display("id_ex_npc: %b, id_ex_sign_ext: %b", id_ex_npc, id_ex_sign_ext);
        $display("id_ex_readdat1: %b, id_ex_readdat2: %b", id_ex_readdat1, id_ex_readdat2);
        $display("id_ex_instr_bits_25_21: %b, 20_16: %b, 15_11: %b", id_ex_instr_bits_25_21, id_ex_instr_bits_20_16, id_ex_instr_bits_15_11);
        $display("EXECUTE -> MEMORY");
        $display("ex_mem_wb: %b, zero: %b, branch: %b", ex_mem_wb, zero, branch);
        $display("memread: %b, memwrite: %b", memread, memwrite);
        $display("ex_mem_npc: %b, rdata2out: %b", ex_mem_npc, rdata2out);
        $display("alu_result: %b, five_bit_muxout: %b", alu_result, five_bit_muxout);
        $display("EXECUTE -> SHIFTLATCH");
        $display("enable_trigger: %b, latch: %b", enable_trigger, latch);
        $display("MEMORY->WRITEBACK");
        $display("mem_pc_src: %b, mem_pc_regwrite: %b, mem_pc_memtoreg: %b", MEM_PCSrc, MEM_WB_regwrite, MEM_WB_memtoreg);
        $display("read_data: %b, mem_alu_result: %b", read_data, mem_alu_result);
        $display("mem_write_reg: %b", mem_write_reg);
        $display("WRITEBACK->DECODE");
        $display("write_back_data: %b", writeback_data);
        #10;
    end

    $finish;
    
end

endmodule;