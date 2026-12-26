module p5a(input clk, input [6:0] a, b, input m, output reg y, output reg [15:0] z);
 function automatic [6:0] f(input [6:0] x, input m); integer k, j; reg [6:0] t [0:1]; begin
  for (j = 0; j < 2; j = j + 1) for (k = 0; k < 7; k = k + 1) t[j][k] = x[(k + j) % 7];
  f = t[m];
 end endfunction
 always @(posedge clk) begin y <= f(a, m) == b; z <= f(b, m) + 16'd1; end
endmodule
