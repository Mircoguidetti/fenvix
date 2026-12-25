module t_mid(input clk, input rst, input [7:0] d, input v, output logic [7:0] q, output logic e); //CLK clk=2
typedef struct {logic [7:0] a; logic b;} u_t; u_t x, y; always_ff @(posedge clk) if (rst) x <= '{default: 0}; else if (v) x <= '{a: d, b: ^d}; always_comb begin y = x; y.a[0] = v; end assign q = y.a; assign e = y.b; endmodule
module t_qf(input clk, input [7:0] d, output logic [7:0] q); //CLK clk=2
class c; static function logic [7:0] f(input logic [7:0] x); return x ^ (x << 1); endfunction endclass always_ff @(posedge clk) q <= c::f(d); endmodule
module t_clsp(input clk, input [7:0] d, output logic [7:0] q); //CLK clk=2
always_ff @(posedge clk) q <= cp#(3)::f(d); endmodule
virtual class cp #(parameter int N = 2); static function logic [7:0] f(input logic [7:0] x); f = x; for (int i = 0; i < N; i++) f = {f[6:0], f[7] ^ f[3]}; endfunction endclass
module t_genfn(input [31:0] d, output [31:0] g, output p); 
genvar i; generate for (i = 0; i < 32; i = i + 1) begin : r if (i % 3 == 0) begin : a assign g[i] = d[31 - i]; end else if (i % 3 == 1) begin : a assign g[i] = r[i-1].t ^ d[i]; end else assign g[i] = d[i]; wire t = d[i] & d[(i * 5) % 32]; end endgenerate assign p = r[4].t | r[31].t; endmodule
module t_2clk(input clk, input clk2, input [7:0] d, output logic [7:0] q, r, output logic s); //CLK clk=2,clk2=6@1
wire k = s ? clk2 : clk; always_ff @(posedge clk) if (d[7:4] == 3) s <= ~s; always_ff @(posedge k) q <= q + d; always_ff @(negedge k) r <= q; endmodule
module t_por(input clk, input [7:0] d, output logic [7:0] q); //CLK clk=2
reg [3:0] por = 4'hf; wire rst_n = ~por[0]; always @(posedge clk) por <= por >> 1; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'h55; else q <= q + d; endmodule
module t_dyn(input clk, input [127:0] d, input [6:0] i, input [4:0] w, output logic [31:0] q, output logic [127:0] m); //CLK clk=2
always_ff @(posedge clk) begin q <= (d >> i) & ((32'd1 << w) - 1); m <= (128'd1 << i) - 128'd1; if (d[0]) m <= ~(128'hffff_ffff_ffff_ffff_ffff << i); end endmodule
module t_sgnmix(input clk, input signed [15:0] a, b, input [15:0] u, output logic signed [31:0] x, y, z, output logic l, m, n, k); //CLK clk=2
always_ff @(posedge clk) begin x <= a * b + u; y <= (a * b) >>> 4; z <= a - b > 0 ? a : -b; l <= a < b; m <= a < u; n <= a + b < 16'sd0; k <= -a == b; end endmodule
module t_avg(input [7:0] a, b, output [7:0] m, output [8:0] n, output [7:0] o); assign m = (a + b) >> 1; assign n = (a + b) >> 1; assign o = (a + b + 0) >> 1; endmodule
module t_sat(input clk, input signed [15:0] a, input signed [15:0] b, output logic signed [15:0] s); //CLK clk=2
wire signed [16:0] t = a + b; always_ff @(posedge clk) s <= t > 17'sd32767 ? 16'sh7fff : t < -17'sd32768 ? 16'sh8000 : t[15:0]; endmodule
module t_real2(input clk, input [7:0] d, output logic [7:0] q); //CLK clk=2
localparam real PI = 3.14159265; logic [7:0] rom[16]; initial for (int i = 0; i < 16; i++) rom[i] = 8'($rtoi(127.0 * $sin(2.0 * PI * i / 16.0) + 128.0)); always_ff @(posedge clk) q <= rom[d[3:0]]; endmodule
module t_fork(input clk, input [7:0] d, output logic [7:0] q, r); //CLK clk=2
always @(posedge clk) begin fork q <= d; r <= q; join end endmodule
module t_alwcomb0(output logic [7:0] y, z, input a); logic [7:0] k; always_comb begin k = 8'h3c; end assign y = k; assign z = a ? k : ~k; endmodule
module t_param2(input clk, input [31:0] d, output [31:0] q); //CLK clk=2
wire [31:0] t[0:4]; assign t[0] = d; generate for (genvar i = 0; i < 4; i++) begin : s stg #(.W(32), .S(1 << i), .INV(i[0])) u(.clk, .d(t[i]), .q(t[i+1])); end endgenerate assign q = t[4]; endmodule
module stg #(parameter W = 8, S = 1, parameter bit INV = 0)(input clk, input [W-1:0] d, output reg [W-1:0] q); localparam [W-1:0] M = {W{INV}}; always @(posedge clk) q <= {d[W-S-1:0], d[W-1 -: S]} ^ M; endmodule
