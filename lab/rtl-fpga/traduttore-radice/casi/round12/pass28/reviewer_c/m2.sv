module _gray #(parameter W = 4)(input [W-1:0] b, output [W-1:0] g, c); assign g = b ^ (b >> 1); for (genvar k = 0; k < W; k++) assign c[k] = ^g[W-1:k]; endmodule
module s1(input [15:0] a, output [15:0] h, d); _gray #(16) w(a, h, d); endmodule
module _mux #(parameter N = 4, W = 8)(input [N*W-1:0] a, input [$clog2(N)-1:0] s, output [W-1:0] y); wire [W-1:0] m [N]; for (genvar k = 0; k < N; k++) assign m[k] = a[k*W +: W]; assign y = m[s]; endmodule
module s2(input [63:0] a, input [2:0] s, output [7:0] w); _mux #(8) t(a, s, w); endmodule
module s3(input [63:0] a, input [2:0] s, output [7:0] w, y); _mux #(8) t(a, s, w); _mux u(a[31:0], s[1:0], y); endmodule
module _reg #(parameter N = 4)(input clk, we, input [7:0] ad, input [31:0] d, output logic [31:0] q); logic [31:0] r [N]; always_ff @(posedge clk) if (we && ad[7:2] < N) r[ad[7:2]] <= d; always_comb q = ad[7:2] < N ? r[ad[7:2]] : 32'hdead; endmodule
module s4(input clk, we, input [7:0] ad, input [31:0] d, output [31:0] p); _reg #(11) w(clk, we, ad, d, p); endmodule
module s5(input clk, we, input [7:0] ad, input [31:0] d, output [31:0] p); _reg #(8) w(clk, we, ad, d, p); endmodule
