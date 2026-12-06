`timescale 1ns / 1ps

module enable_shift_reg_tb;

    reg clk, trigger;
    wire [1:0] latch_val;

    enable_shift_reg shltch(.clk(clk), .trigger(trigger), .latch_val(latch_val));

    integer i,j;

    initial forever #5 clk = ~clk;

    initial begin
        $dumpfile("EnableShiftRegTestBenchWaveForm");
        $dumpvars(0, enable_shift_reg_tb);
        clk = 0;
        trigger = 0;
        i = 0;
        j = 0;
        for(i = 0;  i < 8; i = i + 1)begin
            for(j = 0; j < 3; j = j + 1)begin
                trigger = i[j];
                #1;
                $display("latch value: %b, trigger: %b", latch_val, trigger);
                #9;
            end
        end
        $finish;
    end

endmodule