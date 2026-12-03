`timescale 1ns / 1ps

module check_zero_tb;

    reg [5:0] in_val;
    wire out_val;

    check_zero chck(.in_val(in_val), .zero_result(out_val));
    
    integer i, failed_tests;

    initial begin
        $dumpfile("CheckZeroTestBenchWaveForm");
        $dumpvars(0, check_zero_tb);
        in_val = 0;
        i = 0;
        failed_tests = 0;
        if(out_val !== 0)begin
            failed_tests = failed_tests + 1;
            $display("input value: %b, zero result: %b", in_val, out_val);
        end
        #10;
        for(i = 1; i < 64; i = i + 1) begin
            in_val = i;
            if(out_val === 0)begin
                failed_tests = failed_tests + 1;
                $display("input value: %b, zero result: %b", in_val, out_val);
            end
            #10;
        end
        $display("Tests Failed: %d", failed_tests);
    end

endmodule