module t_1(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [2][3]; always_ff @(posedge clk) m[a[0]][a[2:1]] <= a; assign o = m[a[3]][a[5:4]]; endmodule
module t_2(input clk, input [7:0] a, output logic [7:0] o); logic [2:0][4:0][7:0] m; always_ff @(posedge clk) m[a[1:0]][a[4:2]] <= a; assign o = m[a[6:5]][a[4:2]]; endmodule
module t_3(input clk, input [7:0] a, output logic [7:0] o); logic [4:0][7:0] m [3]; always_ff @(posedge clk) m[a[1:0]][a[4:2]] <= a; assign o = m[a[6:5]][a[4:2]]; endmodule
module t_4(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [2][3]; always_comb begin m = '{default: '0}; m[a[0]][a[2:1]] = a; o = m[a[3]][a[5:4]]; end endmodule
module t_5(input clk, input [7:0] a, output logic [7:0] o); typedef struct packed {logic [2:0][3:0] x; logic [1:0] y;} s; s m [3]; always_ff @(posedge clk) begin m[a[1:0]].x[a[3:2]] <= a[7:4]; m[a[1:0]].y[a[4]] <= a[5]; end assign o = m[a[7:6]].x[a[5:4]] ^ {m[a[3:2]].y, 2'b0}; endmodule
module t_6(input clk, input [7:0] a, output logic [7:0] o, p); logic [7:0] m [5]; always_ff @(posedge clk) begin m[a[2:0]] <= a; if (a[7]) {m[a[5:3]], p} <= {a, m[a[6:4]]}; end assign o = m[a[2:0]]; endmodule
module t_7(input clk, input [7:0] a, output logic [7:0] o, p); logic [7:0] m [8]; always @(posedge clk) begin m[a[2:0]] = a; p <= m[a[5:3]]; m[a[5:3]][a[2:0]] = 1; end assign o = m[a[2:0]]; endmodule
module t_8(input clk, input [7:0] a, output logic [7:0] o); logic [2:0] i; logic [7:0] m [8]; always @(posedge clk) begin i = a[2:0]; m[i] <= a; i = i + 1; m[i] <= ~a; o <= m[i]; end endmodule
module t_9(input clk, input [7:0] a, output logic [7:0] o, p); logic [15:0] x; always_ff @(posedge clk) begin x[a[2:0] * 2 +: 2] <= a[4:3]; x[15 - a[7:5]] <= 1; end assign {o, p} = {x[7:0], x[15:8]}; endmodule
module t_a(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] x, y; always_ff @(posedge clk) begin {x, y} <= {y, x} + a; if (&a[1:0]) {y[3:0], x[7:4]} <= a; end assign o = x ^ y; endmodule
module t_b(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] x; always_comb begin x = a; x[a[2:0]] ^= 1; x[7:4] += 3; x = x << a[1:0]; x[0] = ^x; end assign o = x; endmodule
