module rt_enable_gate(
    input wire check_zero, mem_read, alu_src,
    output wire enable_trigger
);

    assign enable_trigger = check_zero & mem_read & (~alu_src); // must use second register data 

endmodule