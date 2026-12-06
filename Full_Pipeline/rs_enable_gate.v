
module rs_enable_gate(
    input wire check_zero, mem_read;
    output wire enable;
);

    assign enable = check_zero & mem_read;

endmodule