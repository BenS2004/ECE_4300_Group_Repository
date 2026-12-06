`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:49:32 PM
// Design Name: 
// Module Name: mem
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
    input wire [31:0] addr, // Memory Address
    input wire [31:0] write_data, // Memory Address Contents
input wire memread, memwrite, // refer to Lab 2-2 Figure 2.2
output reg [31:0] read_data // Output of Memory Address Contents
);
// Register Declaration
   reg [31:0] DMEM[0:255];  // 256 (2^8) words of 32-bit memory
   integer i;

   initial begin

        read_data <= 0;
        //  Initialize DMEM[0-5] from data.txt
        //  This is testing the MIPS datapath (lab 6)
        // $readmemb("data.txt",DMEM);
        $readmemb("optimization_data.mem", DMEM);
   end
   
   always@(addr) begin
//finish this thread. Hint: Requires 2 if statements
   if (memread) begin
            read_data = DMEM[addr[9:2]];
        end
        else begin
            read_data = 32'b0;
        end

        // MEMWRITE: Store
        if (memwrite) begin
            DMEM[addr[9:2]] = write_data;
        end

end
endmodule // data_memory
