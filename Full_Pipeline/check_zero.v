module check_zero #(parameter WIDTH = 5)(
    input wire [WIDTH - 1: 0]  prev_dst, src,
    output wire zero_result
);

    assign zero_result = ~(|(prev_dst ^ src));

endmodule