module p12(input clk, input [6:0] a, b, input m, output reg y, output reg [15:0] z);
 typedef struct {logic [6:0] p; logic [4:0] q;} t_t;
 function t_t g(input [6:0] x, input m); integer k; begin
  g.q = x[4:0]; if (m) g.p = x; else for (k = 0; k < 7; k = k + 1) g.p[k] = x[6 - k];
 end endfunction
 t_t t; always_comb t = g(a, m);
 always @(posedge clk) begin y <= t.p == b; z <= t.p + 16'd1; end
endmodule
