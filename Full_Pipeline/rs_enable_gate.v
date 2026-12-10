
module rs_enable_gate(
    input wire check_zero, mem_read,
    output wire enable_trigger
);

    assign enable_trigger = check_zero & mem_read;

endmodule