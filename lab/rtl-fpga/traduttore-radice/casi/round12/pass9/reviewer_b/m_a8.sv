module tree #(parameter N = 8, W = 6)(input [N*W-1:0] x, output [W+$clog2(N)-1:0] s);
  if (N == 1) assign s = x; else if (N == 2) assign s = x[W-1:0] + x[2*W-1:W]; else begin : r wire [W+$clog2(N)-2:0] a, b; tree #(N/2, W) l(x[N/2*W-1:0], a); tree #(N/2, W) h(x[N*W-1:N/2*W], b); assign s = a + b; end endmodule
module t(input clk, input [47:0] x, input [2:0] sh, output [8:0] s, output logic [47:0] rot, output logic [5:0] lz); tree u(x, s);
  always_comb begin rot = (x << {sh, 2'b0}) | (x >> (6'd48 - {sh, 2'b0})); lz = 48; for (int i = 0; i < 48; i++) if (x[i]) lz = 6'(47 - i); end
endmodule
