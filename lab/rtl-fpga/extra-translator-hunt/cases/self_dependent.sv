//@ sd_ripple - clk=2
module sd_ripple(input clk, input [7:0] a, b, output [7:0] s); wire [8:0] c; assign c = {(a & b) | (c[7:0] & (a ^ b)), 1'b0}; assign s = a ^ b ^ c[7:0]; endmodule
//@ sd_sra - clk=2
module sd_sra(input clk, input signed [3:0] a, output signed [15:0] y); wire signed [15:0] x; assign x[15:12] = a; assign x[11:0] = 12'(x >>> 4); assign y = x; endmodule
//@ sd_sra1 - clk=2
module sd_sra1(input clk, input signed a, output signed [15:0] y); wire signed [15:0] x; assign x[15] = a; assign x[14:0] = 15'(x >>> 1); assign y = x; endmodule
//@ sd_sra_over - clk=2
module sd_sra_over(input clk, input signed [3:0] a, output signed [15:0] y); wire signed [15:0] x; assign x[15:12] = a; assign x[11:0] = 12'(x >>> 15) ^ 12'h5; assign y = x; endmodule
//@ sd_shr - clk=2
module sd_shr(input clk, input [3:0] a, output [15:0] y); wire [15:0] x; assign x[15:12] = a; assign x[11:0] = 12'(x >> 4) + 12'h1; assign y = x; endmodule
//@ sd_shl - clk=2
module sd_shl(input clk, input [3:0] a, output [15:0] y); wire [15:0] x; assign x[3:0] = a; assign x[15:4] = 12'(x) ^ 12'h111; assign y = x; endmodule
//@ sd_gray - clk=2
module sd_gray(input clk, input [15:0] g, output [15:0] b); assign b = g ^ {1'b0, b[15:1]}; endmodule
//@ sd_gray_wide - clk=2
module sd_gray_wide(input clk, input [79:0] g, output [79:0] b); assign b = g ^ (b >> 1); endmodule
//@ sd_gray_step - clk=2
module sd_gray_step(input clk, input [31:0] g, output [31:0] b); assign b = g ^ (b >> 5) ^ {7'b0, b[31:7]}; endmodule
//@ sd_priority - clk=2
module sd_priority(input clk, input [15:0] r, output [15:0] g); wire [15:0] h; assign h = {h[14:0] | r[14:0], 1'b0}; assign g = r & ~h; endmodule
//@ sd_mux_chain - clk=2
module sd_mux_chain(input clk, input [7:0] s, input [7:0] d, output [7:0] y); assign y = {s[7:1] & {7{1'b1}} | ~s[7:1] & y[6:0], d[0]} ^ (d & 8'hfe); endmodule
//@ sd_cond - clk=2
module sd_cond(input clk, input c, input [7:0] a, output [15:0] y); wire [15:0] x; assign x = c ? {x[7:0], a} : {a, x[15:8]}; assign y = x; endmodule
//@ sd_add_low - clk=2
module sd_add_low(input clk, input [3:0] a, b, output [11:0] y); wire [11:0] x; assign x[3:0] = a; assign x[7:4] = x[3:0] + b; assign x[11:8] = x[7:4] * x[3:0]; assign y = x; endmodule
//@ sd_add_whole - clk=2
module sd_add_whole(input clk, input [3:0] a, output [11:0] y); wire [11:0] x; assign x = {x[7:0], 4'b0} + {8'b0, a}; assign y = x; endmodule
//@ sd_sub_whole - clk=2
module sd_sub_whole(input clk, input [3:0] a, output [11:0] y); wire [11:0] x; assign x = {x[7:0], a} - 12'h010; assign y = x; endmodule
//@ sd_mul_whole - clk=2
module sd_mul_whole(input clk, input [3:0] a, output [11:0] y); wire [11:0] x; assign x = {x[7:0], a} * 12'd3; assign y = x; endmodule
//@ sd_neg - clk=2
module sd_neg(input clk, input [3:0] a, output [11:0] y); wire [11:0] x; assign x = -{x[7:0], a}; assign y = x; endmodule
//@ sd_rep - clk=2
module sd_rep(input clk, input [1:0] a, output [15:0] y); wire [15:0] x; assign x = {{6{x[1:0]}}, x[1:0] ^ 2'b10, a}; assign y = x; endmodule
//@ sd_ext - clk=2
module sd_ext(input clk, input signed [3:0] a, output signed [15:0] y); wire signed [15:0] x; assign x[3:0] = a; assign x[15:4] = 12'($signed(x[3:0])) ^ {8'b0, x[7:4]} & 12'h00f; assign y = x; endmodule
//@ sd_ext_chain - clk=2
module sd_ext_chain(input clk, input signed [3:0] a, output signed [15:0] y); wire signed [15:0] x; assign x = {8'($signed(x[7:4])), 4'($signed(x[3:2])), a}; assign y = x; endmodule
//@ sd_compare - clk=2
module sd_compare(input clk, input [3:0] a, b, output [7:0] y); wire [7:0] x; assign x = {x[5:4] < 2'd2, x[3:0] == b, x[4] ^ x[3], x[3:0] > b, a}; assign y = x; endmodule
//@ sd_reduce - clk=2
module sd_reduce(input clk, input [3:0] a, output [7:0] y); wire [7:0] x; assign x = {^x[6:0], |x[5:0], &x[4:0], ^x[3:0], a}; assign y = x; endmodule
//@ sd_array - clk=2
module sd_array(input clk, input [7:0] a, output [7:0] y); wire [7:0] x [0:7]; assign x[0] = a; for (genvar i = 1; i < 8; i++) assign x[i] = {x[i-1][6:0], x[i-1][7] ^ x[i-1][i-1]}; assign y = x[7]; endmodule
//@ sd_packed2d - clk=2
module sd_packed2d(input clk, input [7:0] a, output [31:0] y); wire [3:0][7:0] x; assign x = {x[2] + 8'd1, x[1] ^ x[0], x[0] >> 1, a}; assign y = x; endmodule
//@ sd_two_vectors - clk=2
module sd_two_vectors(input clk, input [3:0] a, output [15:0] y); wire [7:0] p, q; assign p = {q[3:0] + 4'd1, a}; assign q = {p[7:4] ^ 4'h9, p[3:0] - 4'd2}; assign y = {p, q}; endmodule
//@ sd_two_alias - clk=2
module sdm(input [15:0] i, output [15:0] o); assign o = {i[7:0] ^ 8'h3c, i[3:0], i[3:0] + 4'd1}; endmodule
module sd_two_alias(input clk, input [3:0] a, output [15:0] y); wire [15:0] x, z; assign z = {x[15:4], a}; sdm u(z, x); assign y = x; endmodule
//@ sd_var_index - clk=2
module sd_var_index(input clk, input [2:0] i, input [7:0] a, output [15:0] y); wire [15:0] x; assign x[7:0] = a; assign x[15:8] = {8{x[i]}} ^ x[7:0]; assign y = x; endmodule
//@ sd_always - clk=2
module sd_always(input clk, input [7:0] a, output logic [15:0] y); logic [15:0] x; always_comb begin x[15:8] = x[7:0] >> 2; end always_comb x[7:0] = a ^ 8'h11; assign y = x; endmodule
//@ sd_always_one - clk=2
module sd_always_one(input clk, input [7:0] a, output logic [15:0] y); logic [15:0] x; always_comb begin x[7:0] = a; x[15:8] = x[7:0] + 1; x[3:0] = x[11:8]; end assign y = x; endmodule
//@ sd_signed_mix - clk=2
module sd_signed_mix(input clk, input signed [3:0] a, output [15:0] y); wire signed [15:0] x; assign x = {(8'(x[7:4]) >>> 2) + 8'sd1, x[3:0] <<< 1, a}; assign y = x; endmodule
//@ sd_wide_sra - clk=2
module sd_wide_sra(input clk, input signed [7:0] a, output signed [79:0] y); wire signed [79:0] x; assign x[79:72] = a; assign x[71:0] = 72'(x >>> 8); assign y = x; endmodule
//@ sd_wide_cond - clk=2
module sd_wide_cond(input clk, input [2:0] s, input [79:0] a, output [79:0] y); wire [79:0] x; assign x = a ^ {x[78:0] & {79{s[0]}}, s[1]} ^ {1'b0, 79'b0}; assign y = x; endmodule
