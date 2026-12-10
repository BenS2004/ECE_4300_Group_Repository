module alu_opperand_mux #(parameter WIDTH = 32)(
    input wire [WIDTH - 1:0] opperand_src_alu, opperand_src_reg, opperand_src_mem,
    input wire mem_read, check_zero,
    output wire [WIDTH - 1:0] result_opperand
);

    wire [WIDTH - 1:0] result_intermediate;
    assign result_intermediate = mem_read ? opperand_src_mem : opperand_src_alu;

    assign result_opperand = check_zero ?  result_intermediate : opperand_src_reg;

endmodule