`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:54:53 PM
// Design Name: 
// Module Name: data_memory
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


/*Instantiates and serves as the data mememory. 
Its inputs are alu_result, rdata2out, memwrite, and memread, which stem from the EX/MEM latch.
The output, read_data, goes to the MEM/WB latch. 
If memread is true, then read_data is re-assigned as the value in current address. If memwrite is true,
then read_data is unaltered, and instead, the value in the current address is changed to rdata2out. 
*/


module data_memory (
    input wire clk, enable,
    input wire [31:0] addr,
    input wire [31:0] write_data,
    input wire memread, memwrite,
    output reg [31:0] read_data
);

    reg [31:0] DMEM [0:255];
    integer i;

    initial begin
        //$readmemb("data.mem", DMEM);
        $readmemb("optimization_data.mem", DMEM);
        for (i = 0; i < 6; i = i + 1)
            $display("DMEM[%0d] = %0b", i, DMEM[i]);
    end

    // Asynchronous read
    always @(*) begin
        if (memread && enable != 0)
            read_data = DMEM[addr[7:0]];
        else if(enable != 0)
            read_data = 32'b0;
    end

    // Synchronous write
    always @(posedge clk) begin
        if (memwrite && enable != 0)
            DMEM[addr[7:0]] <= write_data;
    end

endmodule


