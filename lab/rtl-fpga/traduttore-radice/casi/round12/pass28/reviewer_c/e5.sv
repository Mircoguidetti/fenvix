module f1(input [7:0] a, input signed [7:0] s, input [2:0] n, output logic [15:0] o); // array default and pattern
 logic [7:0] m [4]; always_comb begin m = '{0: a, 3: ~a, default: 8'h11}; if (n < 4) m[n[1:0]] = s; end assign o = {m[0] ^ m[2], m[1] + m[3]}; endmodule
module f2(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [3:0] m [2][3]; always_ff @(posedge clk) if (n == 7) m <= '{default: '0}; else if (n == 6) m <= '{'{1, 2, 3}, '{default: 4'd9}}; else m[n[0]][n[2:1]] <= a; assign o = {m[0][0], m[0][2], m[1][1], m[1][0]}; endmodule
module f3(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 typedef struct packed {logic [3:0] x, y;} s; s m [3]; always_ff @(posedge clk) if (n == 7) m <= '{default: '{x: 5, y: 6}}; else if (n == 6) m <= '{default: '{default: 4'd3}}; else m[1].x <= a; assign o = {m[0], m[1]} ^ m[2]; endmodule
module f4(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [300]; always_ff @(posedge clk) if (n == 7) m <= '{default: 8'h5a}; else m[{n, a[5:0]}] <= a; assign o = m[a + n]; endmodule
module f5(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [3:0]; logic [7:0] q [0:3]; always_ff @(posedge clk) begin m <= '{a, 1, 2, a + 1}; q <= '{3: a, default: 8'd7}; end assign o = {m[3] ^ q[3], m[0] ^ q[0]}; endmodule
module f6(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [2:-1]; always_ff @(posedge clk) begin m <= '{-1: a, 2: ~a, default: 8'd7}; end assign o = {m[-1], m[2]}; endmodule
module f7(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [2][2]; always_ff @(posedge clk) begin m <= '{0: '{1: a, default: 3}, default: '{default: 8'd9}}; if (n[0]) m[n[1]] <= '{a, ~a}; end assign o = {m[0][n[1]], m[1][n[2]]}; endmodule
module f8(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic signed [7:0] m [2]; always_ff @(posedge clk) begin m <= '{default: 4'sd9}; if (n[0]) m <= '{2{a}}; if (n[1]) m <= '{4'sd8, 4'hf}; end assign o = {m[0], m[1]}; endmodule
module f9(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [2]; function automatic void g(output logic [7:0] z [2], input logic [7:0] x); z = '{default: x}; z[1] = 3; endfunction always_comb g(m, a); assign o = {m[0], m[1]}; endmodule
