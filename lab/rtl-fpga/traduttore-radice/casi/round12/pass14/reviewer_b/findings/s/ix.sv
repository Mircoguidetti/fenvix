module t_i1(input clk, input [1:0] i, input [3:0][7:0] d, output logic [3:0][7:0] q); //CLK clk=2
always_ff @(posedge clk) q[i + 1] <= d[i]; endmodule
module t_i2(input clk, input [1:0] i, j, input [7:0] d, output logic [31:0] q); //CLK clk=2
logic [7:0] m [4][4]; always_ff @(posedge clk) m[i][j + 1] <= d; assign q = {m[0][0], m[1][1], m[2][2], m[3][0]}; endmodule
module t_i3(input clk, input [2:0] i, input [7:0] d, output logic [31:0] q); //CLK clk=2
typedef struct packed {logic [3:0][7:0] a; logic v;} s_t; s_t s; always_ff @(posedge clk) s.a[i] <= d; assign q = s.a; endmodule
module t_i4(input clk, input [2:0] i, input [7:0] d, output logic [31:0] q); //CLK clk=2
function automatic logic [31:0] f(input [31:0] x, input [2:0] k, input [7:0] v); logic [3:0][7:0] t; t = x; t[k] = v; return t; endfunction always_ff @(posedge clk) q <= f(q, i, d); endmodule
module t_i5(input clk, input [1:0] i, input [7:0] d, output logic [31:0] q); //CLK clk=2
logic [7:0] m [4]; int k; always_comb k = i + 1; always_ff @(posedge clk) m[k] <= d; assign q = {m[0], m[1], m[2], m[3]}; endmodule
module t_i6(input clk, input [1:0] i, input [7:0] d, output logic [31:0] q); //CLK clk=2
logic [7:0] m [4]; always_ff @(posedge clk) {m[i + 1], m[0][3:0]} <= {d, 4'h3}; assign q = {m[0], m[1], m[2], m[3]}; endmodule
module sm(input clk, input [2:0] k, input [7:0] d, output logic [31:0] q); logic [7:0] m [4]; always_ff @(posedge clk) m[k] <= d; assign q = {m[0], m[1], m[2], m[3]}; endmodule
module t_i7(input clk, input [2:0] i, input [7:0] d, output logic [31:0] q); //CLK clk=2
sm u(.k(i), .*); endmodule
module t_i8(input clk, input [2:0] i, input [7:0] d, output logic [31:0] q); //CLK clk=2
always_ff @(posedge clk) q[8*i +: 8] <= d; endmodule
module t_i9(input clk, input [2:0] i, input [3:0] d, output logic [3:0] q, output logic [3:0] r); //CLK clk=2
always_ff @(posedge clk) for (int k = 0; k < 4; k++) q[k + i] <= d[k]; always_comb begin r = 0; r[i] = 1; end endmodule
module t_i10(input clk, input [2:0] i, input [7:0] d, input [1:0] j, output logic [31:0] q); //CLK clk=2
logic [0:3][7:0] m; always_ff @(posedge clk) begin m[i] <= d; m[2'(j)] <= ~d; end assign q = m; endmodule
module t_i11(input clk, input [1:0] i, input [7:0] d, output logic [31:0] q); //CLK clk=2
logic [7:0] m [4]; always_ff @(posedge clk) begin automatic int k; k = i; m[k ^ 5] <= d; end assign q = {m[0], m[1], m[2], m[3]}; endmodule
module t_i12(input clk, input [3:0] i, input [7:0] d, output logic [31:0] q); //CLK clk=2
logic [7:0] m [4]; always_ff @(posedge clk) m[i >> 1] <= d; assign q = {m[0], m[1], m[2], m[3]}; endmodule
module t_i13(input clk, input [2:0] i, input [7:0] d, output logic [31:0] q, output [7:0] z); //CLK clk=2
logic [7:0] m [4]; always_ff @(posedge clk) if (i < 4) m[i] <= d; assign q = {m[0], m[1], m[2], m[3]}; assign z = m[i]; endmodule
module t_i14(input clk, input [2:0] i, input [7:0] d, output logic [31:0] q); //CLK clk=2
logic [7:0] m [4]; always_latch if (clk) m[i] = d; assign q = {m[0], m[1], m[2], m[3]}; endmodule
module t_i15(input clk, input [2:0] i, input d, output logic [3:0] q); //CLK clk=2
always_ff @(posedge clk) q[i -: 1] <= d; endmodule
module t_i16(input clk, input [1:0] i, input [3:0] d, output logic [7:0] q); //CLK clk=2
always_ff @(posedge clk) q[(i + 1) * 4 -: 4] <= d; endmodule
