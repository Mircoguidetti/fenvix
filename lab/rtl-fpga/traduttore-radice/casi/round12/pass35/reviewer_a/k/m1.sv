module t(input clk, input signed [7:0] a, input signed [3:0] b, input [2:0] s, output reg signed [15:0] y, output reg [15:0] z); // signed corners through functions and ports
function signed [7:0] sat(input signed [8:0] x); sat = x > 127 ? 127 : x < -128 ? -128 : x[7:0]; endfunction
always @(posedge clk) begin y <= sat(a + b) * b; z <= {8'h0, sat(a - b)} + (a >>> s) - {a, b}; end endmodule
