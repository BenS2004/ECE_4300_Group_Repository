`timescale 1ns/1ps

`include "fetch.v"
`include "decode.v"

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
`include "enable_shift_reg.v"
`include "memory.v"

module optimization_execution_tb;

// Inputs to fetch
reg clk, rst;

// Fetch outputs to Decode
wire [31:0] if_id_instr;
wire [31:0] if_id_npc;

// Decode outputs to Execute
wire [1:0] id_ex_wb;
wire [2:0] id_ex_mem;
wire [3:0] id_ex_execute;
wire [31:0] id_ex_npc, id_ex_readdat1, id_ex_readdat2, id_ex_sign_ext;
wire [4:0] id_ex_instr_bits_25_21, id_ex_instr_bits_20_16, id_ex_instr_bits_15_11;

// Outputs from Execute to Memory
wire branch, memread, memwrite, zero;
wire [1:0] ex_mem_wb;
wire [2:0] ex_mem_mem;
wire [31:0] ex_mem_npc, ex_mem_alu_result, ex_mem_rdata2out;
wire [4:0] ex_mem_five_bit_muxout;

// Outputs from Execute to Shift Register
wire enable_trigger;
wire [1:0] latch;

//Outputs from Memory to Fetch
wire ex_mem_pc_src;

//Outputs from Memory to Write Back
wire mem_wb_regwrite, mem_wb_memtoreg;
wire [31:0] mem_wb_writedata, mem_wb_alu_result;
wire [4:0] mem_wb_write_reg;

//Outputs from Writeback
wire [31:0] wb_de_write_data;



fetch f0(.clk(clk), .rst(rst), .ex_mem_pc_src(ex_mem_pc_src), .ex_mem_npc(ex_mem_npc),
    .if_id_instr(if_id_instr), .if_id_npc(if_id_npc), .enable(~latch[0]));

decode d0(.clk(clk), .rst(rst), .wb_reg_write(mem_wb_regwrite), .wb_write_reg_location(mem_wb_write_reg),
    .mem_wb_write_data(wb_de_write_data), .if_id_instr(if_id_instr), .if_id_npc(if_id_npc),
    .id_ex_wb(id_ex_wb), .id_ex_mem(id_ex_mem), .id_ex_execute(id_ex_execute),
    .id_ex_npc(id_ex_npc), .id_ex_readdat1(id_ex_readdat1), .id_ex_readdat2(id_ex_readdat2),
    .id_ex_sign_ext(id_ex_sign_ext), .id_ex_instr_bits_25_21(id_ex_instr_bits_25_21),
    .id_ex_instr_bits_20_16(id_ex_instr_bits_20_16), .id_ex_instr_bits_15_11(id_ex_instr_bits_15_11),
    .enable(~latch[0]));

// signals
wire [31:0] adder_out, b, aluout, alusrc_one, alusrc_two;//internal wires to connect internal EXECUTE components together
wire [4:0] muxout;
wire [2:0] control;
wire aluzero, zero_check_one, zero_check_two, rs_enable_trigger, rt_enable_trigger;
wire [5:0] sub_out_one, sub_out_two;

adder adder3(.add_in1(id_ex_npc), .add_in2(id_ex_sign_ext), .add_out(adder_out));

subtractor sub1(.src(id_ex_instr_bits_25_21), .prev_dst(ex_mem_five_bit_muxout), .sub_result(sub_out_one));

subtractor sub2(.src(id_ex_instr_bits_20_16), .prev_dst(ex_mem_five_bit_muxout), .sub_result(sub_out_two));

check_zero zero1(.in_val(sub_out_one), .zero_result(zero_check_one));

check_zero zero2(.in_val(sub_out_two), .zero_result(zero_check_two));

alu_opperand_mux rs_mux(.opperand_src_reg(id_ex_readdat1), .opperand_src_alu(ex_mem_alu_result),
.opperand_src_mem(wb_de_write_data), .result_opperand(alusrc_one),
.check_zero(zero_check_one), .mem_read(id_ex_mem[1]));

alu_opperand_mux rt_mux(.opperand_src_reg(id_ex_readdat2), .opperand_src_alu(ex_mem_alu_result),
.opperand_src_mem(wb_de_write_data), .result_opperand(alusrc_two),
.check_zero(zero_check_two), .mem_read(id_ex_mem[1]));

rs_enable_gate rs_gate(.check_zero(zero_check_one), .mem_read(id_ex_mem[1]), 
.enable_trigger(rs_enable_trigger));

rt_enable_gate rt_gate(.check_zero(zero_check_two), .mem_read(id_ex_mem[1]),
.alu_src(id_ex_execute[0]), .enable_trigger(rt_enable_trigger));

assign enable_trigger = rs_enable_trigger | rt_enable_trigger;

bottom_mux bottom_mux3(.a(id_ex_instr_bits_15_11),  //in case of error, check this
.b(id_ex_instr_bits_20_16), .sel(id_ex_execute[3]),.y(muxout)); 

alu_control alu_control3(.funct(id_ex_sign_ext[5:0]), .aluop(id_ex_execute[2:1]), .select(control));

alu alu3(.a(alusrc_one), .b(b), // b <= output of top_mux
.control(control), .result(aluout), .zero(aluzero));

top_mux top_mux3( .y(b), // output of mux is 32 bit "b" wire
.a(id_ex_sign_ext), .b(alusrc_two), // input a = 1'b1, b = 1'b0
.alusrc(id_ex_execute[0]));

ex_mem ex_mem3( .clk(clk), .enable(~latch[0]),
.ctlwb_out(id_ex_wb), // inputs, which should stem from intermediate modules 
.ctlm_out(id_ex_mem), .adder_out(adder_out), .aluzero(aluzero), .aluout(aluout), 
.readdat2(id_ex_readdat2), .muxout(muxout),  .wb_ctlout(ex_mem_wb), // outputs going to FETCH or MEM/WB
.branch(branch),  .memread(memread), .memwrite(memwrite), .add_result(ex_mem_npc),
.zero(zero), .alu_result(ex_mem_alu_result), .rdata2out(ex_mem_rdata2out), .five_bit_muxout(ex_mem_five_bit_muxout));
    
enable_shift_reg shltch(.clk(clk), .trigger(enable_trigger), .latch_val(latch));

memory m0( .clk(clk), .enable(~latch[1]), .wb_ctlout(ex_mem_wb), 
.branch(branch), .memread(memread), .memwrite(memwrite), .zero(zero), 
.alu_result(ex_mem_alu_result), .rdata2out(ex_mem_rdata2out), 
.five_bit_muxout(ex_mem_five_bit_muxout), .MEM_PCSrc(ex_mem_pc_src),
.MEM_WB_regwrite(mem_wb_regwrite), .MEM_WB_memtoreg(mem_wb_memtoreg),
.read_data(mem_wb_writedata), .mem_alu_result(mem_wb_alu_result), 
.mem_write_reg(mem_wb_write_reg));

mux writeback_mux(
    .a_true(mem_wb_writedata),
    .b_false(mem_wb_alu_result),
    .sel(mem_wb_memtoreg),
    .y(wb_de_write_data)
);

integer i;

initial forever #5 clk = ~clk;

initial begin
    $dumpfile("optimization_execution_tb.vcd");
    $dumpvars(0, optimization_execution_tb);
    clk = 0;
    rst = 1;
    #10;
    rst = 0;

    for(i = 0; i < 10; i = i + 1) begin
        $display("i: %d ------", i);
        $display("Fetch Stage");
        $display("ex_mem_pc_src: %b, ex_mem_npc: %h", ex_mem_pc_src, ex_mem_npc);
        $display("if_id_instr: %h, if_id_npc: %h", if_id_instr, if_id_npc);
        $display("Decode Stage");
        $display("wb_de_write_data: %h, mem_wb_write_reg: %b, mem_wb_write_data: %h", wb_de_write_data, mem_wb_write_reg, wb_de_write_data);
        $display("id_ex_execute: %b, id_ex_mem: %b, id_ex_wb: %b", id_ex_execute, id_ex_mem, id_ex_wb);
        $display("id_ex_npc: %h, id_ex_readdat1: %h, id_ex_readdat2: %h, id_ex_sign_ext: %h", 
            id_ex_npc, id_ex_readdat1, id_ex_readdat2, id_ex_sign_ext);
        $display("id_ex_instr_bits_25_21: %b, 20_16: %b, 15_11: %b",
            id_ex_instr_bits_25_21, id_ex_instr_bits_20_16, id_ex_instr_bits_15_11);
        $display("Execute Stage");
        $display("Adder; id_ex_npc: %h, id_ex_sign_ext: %h, adder_out: %h", id_ex_npc, id_ex_sign_ext, adder_out);
        $display("Subtractor 1; id_ex_instr_bits_25_21: %b, ex_mem_five_bit_muxout: %b, sub_out_one: %b", 
            id_ex_instr_bits_25_21, ex_mem_five_bit_muxout, sub_out_one);
        $display("Subtractor 2; id_ex_instr_bits_20_16: %b, ex_mem_five_bit_muxout: %b, sub_out_two: %b", 
            id_ex_instr_bits_20_16, ex_mem_five_bit_muxout, sub_out_two);
        $display("Check Zero 1; sub_out_one: %b, zero_check_one: %b", sub_out_one, zero_check_one);
        $display("Check Zero 2; sub_out_two: %b, zero_check_two: %b", sub_out_two, zero_check_two);
        $display("ALU Operand Mux 1; id_ex_readdat1: %h, ex_mem_alu_result: %h", 
            id_ex_readdat1, ex_mem_alu_result);
        $display("mem_wb_write_data: %h, check_zero_one: %b, mem_read: %b, alusrc_one: %h" 
            ,wb_de_write_data, zero_check_one, id_ex_mem[1], alusrc_one);
        $display("ALU Operand Mux 2; id_ex_readdat2: %h, ex_mem_alu_result: %h",
            id_ex_readdat2, ex_mem_alu_result);
        $display("mem_wb_write_data: %h, check_zero_two: %b, mem_read: %b, alusrc_two: %h",
            wb_de_write_data, zero_check_two, id_ex_mem[1], alusrc_two);
        $display("RS Gate; check_zero_one: %b, mem_read: %b, rs_enable_trigger: %b",
            zero_check_one, id_ex_mem[1], rs_enable_trigger);
        $display("RT Gate; check_zero_two: %b, mem_read: %b, alu_src: %b, rt_enable_trigger: %b",
            zero_check_two, id_ex_mem[1], id_ex_execute[0], rt_enable_trigger);
        $display("Enable Triger: %b", enable_trigger);
        $display("Bottom Mux; id_ex_instr_bits_15_11: %b, id_ex_instr_bits_20_16: %b",
            id_ex_instr_bits_15_11, id_ex_instr_bits_20_16);
        $display("reg_dst: %b, muxout: %b", id_ex_execute[3], muxout);
        $display("Top Mux; a: %h, b: %h, alu_src: %b, y: %h", id_ex_sign_ext, alusrc_two, id_ex_execute[0], b);
        $display("ALU Control; funct: %b, alu_op: %b, control: %b", id_ex_sign_ext[5:0], id_ex_execute[2:1], control);
        $display("ALU; alusrc_one: %h, b: %h, control: %b, result: %h, aluzero: %b",
            alusrc_one, b, control, aluout, aluzero);
        $display("Ex->Mem; enable: %b, id_ex_wb: %b, id_ex_mem: %b, alu_zero: %b",
            ~latch[0], id_ex_wb, id_ex_mem, aluzero);
        $display("adder_out: %h, aluout: %h, id_ex_readdat2: %h, muxout: %h",
            adder_out, aluout, id_ex_readdat2, muxout);
        $display("ex_mem_wb: %b, branch: %b, memread: %b, memwrite: %b, zero: %b",
            ex_mem_wb, branch, memread, memwrite, zero);
        $display("ex_mem_npc: %h, ex_mem_alu_result: %h", ex_mem_npc, ex_mem_alu_result);
        $display("ex_mem_rdata2out: %h, ex_mem_five_bit_muxout: %b", ex_mem_rdata2out, ex_mem_five_bit_muxout);
        $display("Shift Latch");
        $display("enable trigger: %b, latch: %b", enable_trigger, latch);
        $display("Memory Stage");
        $display("enable: %b, branch: %b, memread: %b, memwrite: %b", ~latch[1], branch, memread, memwrite);
        $display("ex_mem_alu_result: %h, ex_mem_rdata2out: %h", ex_mem_alu_result, ex_mem_rdata2out);
        $display("ex_mem_wb: %b, ex_mem_five_bit_muxout: %b", ex_mem_wb, ex_mem_five_bit_muxout);
        $display("ex_mem_pc_src: %b, mem_wb_regwrite %b, mem_wb_memtoreg: %b",
            ex_mem_pc_src, mem_wb_regwrite, mem_wb_memtoreg);
        $display("mem_wb_writedata: %h, mem_wb_alu_result: %h, mem_write_reg",
            mem_wb_writedata, mem_wb_alu_result, mem_wb_write_reg);
        $display("Write Back Stage");
        $display("mem_wb_writedata: %h, mem_wb_alu_result: %h, mem_wb_memtoreg: %b",
            mem_wb_writedata, mem_wb_alu_result, mem_wb_memtoreg);
        $display("wb_de_write_data: %h", wb_de_write_data);
        $display("-----------------------------------");
        #10;
    end
    $finish;
end



endmodule