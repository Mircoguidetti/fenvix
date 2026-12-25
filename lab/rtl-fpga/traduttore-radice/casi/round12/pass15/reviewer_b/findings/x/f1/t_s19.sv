package pk; int cnt = 0; logic [7:0] sh = 8'h3c; typedef struct packed {logic clk; logic rst_n;} cr_t; typedef enum logic [1:0] {A,B,C} e_t; function automatic logic [7:0] rot(logic [7:0] x, int n); return (x << n) | (x >> (8-n)); endfunction class cl #(int W=8); static function logic [W-1:0] rev(logic [W-1:0] x); for (int i=0;i<W;i++) rev[i] = x[W-1-i]; endfunction endclass endpackage
function automatic logic [7:0] uf(logic [7:0] x); return x ^ 8'h5a; endfunction
logic [7:0] uv = 9;
interface bi(input logic clk); logic [7:0] d, q; logic v; modport m(output d, v, input q); modport s(input d, v, clk, output q); function automatic logic [7:0] pl(input logic [7:0] x); return x + 1; endfunction endinterface
module sl(bi.s b); always_ff @(posedge b.clk) if (b.v) b.q <= b.d; endmodule
module ms(bi.m b, input [7:0] a); assign b.d = a; assign b.v = a[0]; endmodule
module nonansi(clk, a, y); input clk; input [7:0] a; output [7:0] y; reg [7:0] y; always @(posedge clk) y <= a; endmodule
module bn(input clk, input [7:0] q); logic [7:0] s; always_ff @(posedge clk) s <= q; endmodule
module t_s19(input clk, input [130:0] d, output logic [7:0] y); always_comb casez (d) {1'b1, 130'b?}: y = 1; {2'b01, 65'b?, 64'h123456789abcdef0}: y = 2; 131'h5: y = 3; default: y = d[70 +: 8]; endcase endmodule
