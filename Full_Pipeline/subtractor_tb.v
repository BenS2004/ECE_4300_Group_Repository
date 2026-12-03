`timescale 1ns / 1ps

module subtractor_tb();

    reg [4:0] input_a;
    reg [4:0] input_b;
    wire [5:0] result;
    wire [5:0] check;

    subtractor sub(.src(input_a), .prev_dst(input_b), .sub_result(result));
    assign check = {1'b0, input_b} + (~{1'b0, input_a}) + 2;

    integer i, j, failed_tests;

    initial begin
        $dumpfile("SubtractorTestBenchWaveForm");
        $dumpvars(0, subtractor_tb);
        input_a = 0;
        input_b = 0;
        i = 0; 
        j = 0;
        failed_tests = 0;
        for(i = 0; i < 32; i = i + 1)begin
            input_a = i;
            for(j = 0; j < 32; j = j+1)begin
                input_b = j;
                    $display("i: %d, j: %d", i, j);
                    $display("a = %b, b = %b, result = %b, check = %b", input_a, input_b, result, check);
                    $display("a = %d, b = %d, result = %d, check = %d", input_a, input_b, result, check);
                if(check !== result) begin    
                    failed_tests = failed_tests + 1;
                end
                #10;
            end
        end
        $display("Tests Failed: %d", failed_tests);
        $finish;
    end

endmodule