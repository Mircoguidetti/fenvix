`include "bs.vh"
module bs(input clk, output reg [7:0] q); parameter P = "a\\b"; initial q = 0; always @(posedge clk) begin q <= `INC(q); `LOG("x") end endmodule
