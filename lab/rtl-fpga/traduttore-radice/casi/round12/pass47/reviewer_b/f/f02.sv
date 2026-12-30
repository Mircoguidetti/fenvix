// interface arrays with modports through a generate, parameterised struct types, unpacked array ports in slices, port defaults
interface hs #(parameter W = 8); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); endinterface
module mux4 #(parameter N = 4, W = 8) (input logic clk, rst, hs.s i [N], hs.m o, output logic [1:0] who);
  logic [N-1:0] v, r; logic [W-1:0] d [N]; for (genvar g = 0; g < N; g++) begin assign v[g] = i[g].v, d[g] = i[g].d, i[g].r = r[g]; end
  logic [1:0] last; always_comb begin who = last; for (int k = N; k >= 1; k--) if (v[2'(last + k)]) who = 2'(last + k); o.v = |v; o.d = d[who]; r = '0; r[who] = o.r; end
  always_ff @(posedge clk) if (rst) last <= 0; else if (o.v & o.r) last <= who; endmodule
module rg #(parameter W = 8) (input logic clk, rst, hs.s i, hs.m o); always_ff @(posedge clk) if (rst) o.v <= 0; else if (i.r) begin o.v <= i.v; o.d <= i.d; end assign i.r = ~o.v | o.r; endmodule
module sumr #(parameter N = 3) (input logic [7:0] a [N], input logic [7:0] k = 8'd1, output logic [9:0] y); always_comb begin y = k; foreach (a[i]) y += a[i]; end endmodule
module f02 (input logic clk, rst, input logic [3:0] v, input logic [31:0] d, output logic [3:0] r, output logic ov, input logic orr, output logic [7:0] od, output logic [1:0] who, output logic [9:0] y0, y1);
  hs #(8) a [4] (), b [4] (), c (); for (genvar g = 0; g < 4; g++) begin : k assign a[g].v = v[g], a[g].d = d[8*g +: 8], r[g] = a[g].r; rg u(.clk, .rst, .i(a[g]), .o(b[g])); end
  mux4 m(.clk, .rst, .i(b), .o(c), .who); assign ov = c.v, od = c.d, c.r = orr;
  logic [7:0] w [6]; always_ff @(posedge clk) for (int i = 0; i < 6; i++) w[i] <= i == 0 ? od : w[i-1]; sumr s0(.a(w[0:2]), .y(y0)), s1(.a(w[3:5]), .k(od), .y(y1));
endmodule
