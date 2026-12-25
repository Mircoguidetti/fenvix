module t(input clk, input [7:0] a, input [7:0] b, input [7:0] c, output [47:0] y);
logic [7:0] T[8];
task automatic f(input [7:0] x, input [7:0] y, input [2:0] n, output [7:0] r); logic [7:0] v, w; logic [7:0] m[4]; if (n == 0) begin return;end g(x, m[2][x[2:0]], n - 3'd1, w); endtask
task automatic g(input [7:0] x, input [7:0] y, input [2:0] n, output [7:0] r); logic [7:0] v, w; logic [7:0] m[4]; if (n == 0) begin return;end f(8'(n), (T[3'(n)] >> 1), n - 3'd1, v); for (int i0=0; i0<2; i0++)  r = (8'd14 + m[2][3 +: 2]); endtask
logic [7:0] k, h, s; logic [7:0] ar[2];
always_comb begin f(a, s, 3'(c[1:0] % 3), k);end
logic [7:0] l; always_latch if (!clk) begin f(a, b, 3'(c[1:0] % 3), l);end
assign y = {k, h, s, l, ar[0], ar[1]};
endmodule
