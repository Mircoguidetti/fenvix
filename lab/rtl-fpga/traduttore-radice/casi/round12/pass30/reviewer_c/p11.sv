module p11(input clk, input [6:0] a, b, input m, output reg y, output reg [15:0] z);
 typedef logic [6:0] t_t [0:1];
 function t_t g(input [6:0] x); integer k, j; begin
  for (j = 0; j < 2; j = j + 1) for (k = 0; k < 7; k = k + 1) g[j][k] = x[(k + j) % 7];
 end endfunction
 t_t t; always_comb t = g(a);
 always @(posedge clk) begin y <= t[0] == b; z <= t[m] + 16'd1; end
endmodule
