module bb9(input clk, input [3:0] a, input [31:0] d, output logic [31:0] y);
 logic [31:0] m [0:3]; function [7:0] sel(input [7:0] x); sel = x; endfunction
 always @(posedge clk) begin m[(a + d) >> 1] <= d; m[{a,a[0]}] <= 3; m[d[a +: 5]] <= 7; m[sel(a)] <= 9; y <= m[a[1:0]]; end
endmodule
