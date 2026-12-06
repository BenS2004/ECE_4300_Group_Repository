module check_zero #(parameter WIDTH = 6)(
    input wire [WIDTH - 1: 0] in_val,
    output wire zero_result
);

    assign zero_result = ~(|in_val);

endmodule