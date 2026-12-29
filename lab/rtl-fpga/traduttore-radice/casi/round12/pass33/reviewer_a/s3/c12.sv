module s(output [3:0] q); assign q = 4'd9; endmodule
module t(input clk, output logic [3:0] y); wire [3:0] w; s u(w); function [3:0] f(input [3:0] x); f = x + w; endfunction logic [3:0] r = f(1); always_ff @(posedge clk) r <= r + 1; assign y = r; endmodule
