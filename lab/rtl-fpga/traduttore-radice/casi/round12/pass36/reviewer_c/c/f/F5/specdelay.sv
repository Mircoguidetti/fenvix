`timescale 1ns/1ps
module t(input clk, input [7:0] d, output reg [7:0] q); parameter TCQ = 1; reg [7:0] r; always @(posedge clk) begin r <= #TCQ d; q <= #(TCQ) r; end endmodule
