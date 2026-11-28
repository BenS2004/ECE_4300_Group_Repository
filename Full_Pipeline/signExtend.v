`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 12:38:05 PM
// Design Name: 
// Module Name: signExtend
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


module signExtend #(parameter WIDTH = 32)(
    input wire [(WIDTH / 2) - 1:0] immediate,
    output wire [WIDTH - 1:0] extended
);

    assign extended = { {(WIDTH / 2){immediate[15]}}, immediate[15:0]};

endmodule
