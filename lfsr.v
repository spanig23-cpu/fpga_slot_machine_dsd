`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2023 12:19:00 PM
// Design Name: 
// Module Name: lfsr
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

module lfsr #(
    parameter [31:0] SEED = 32'h00000001
)(
    output wire [3:0] out,  // Output in the range 0-9
    input wire clk,
    input wire reset
);
    localparam [31:0] SAFE_SEED = (SEED == 32'd0) ? 32'd1 : SEED;
    reg [31:0] lfsr = SAFE_SEED;

    // XOR feedback taps for a maximal-length 32-bit LFSR
    wire feedback = lfsr[31] ^ lfsr[21] ^ lfsr[1] ^ lfsr[0];

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            lfsr <= SAFE_SEED;
        end else if (lfsr == 32'd0) begin
            lfsr <= SAFE_SEED; // Recover from the all-zero state
        end else begin
            lfsr <= {lfsr[30:0], feedback};
        end
    end

    // Map the random state to a digit from 0 to 9
    assign out = lfsr % 32'd10;
endmodule

