module t90(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q); localparam W = 4; logic [7:0] m [8]; always_ff @(posedge clk) m[W'(n)] <= d; assign q = m[n[2:0]]; endmodule
module t91(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q); logic [7:0] m [8]; always_ff @(posedge clk) m[4'(n)] <= d; assign q = m[n[2:0]]; endmodule
module t92(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q); typedef logic [3:0] i_t; logic [7:0] m [8]; always_ff @(posedge clk) m[i_t'(n)] <= d; assign q = m[n[2:0]]; endmodule
module t93(input clk, input [5:0] n, input d, output logic [7:0] q); parameter W = 4; always_ff @(posedge clk) q[W'(n)] <= d; endmodule
module t94(input clk, input [5:0] n, input d, output logic [7:0] q); parameter D = 9; always_ff @(posedge clk) q[$clog2(D)'(n)] <= d; endmodule
module t95(input clk, input [5:0] n, input [1:0] d, output logic [7:0] q); parameter W = 4; always_ff @(posedge clk) q[W'(n + 1) +: 2] <= d; endmodule
module t96(input clk, input [5:0] n, k, input [7:0] d, output logic [7:0] q); parameter W = 4; logic [7:0] m [8]; always_ff @(posedge clk) m[W'(n + k)] <= d; assign q = m[n[2:0]]; endmodule
module t97(input clk, input [5:0] n, k, input [7:0] d, output logic [7:0] q); logic [7:0] m [8]; always_ff @(posedge clk) m[$bits(d)'(n - k)] <= d; assign q = m[n[2:0]]; endmodule
