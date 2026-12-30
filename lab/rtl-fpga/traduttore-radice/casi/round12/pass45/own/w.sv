module t1(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q); localparam W = 4; logic [7:0] m [8]; always_ff @(posedge clk) m[W'(n)] <= d; assign q = m[n[2:0]]; endmodule
module t2(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q); localparam W = 3; logic [7:0] m [8]; always_ff @(posedge clk) m[W'(n)] <= d; assign q = m[n[2:0]]; endmodule
module t3(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q); typedef logic [3:0] i_t; logic [7:0] m [8]; always_ff @(posedge clk) m[i_t'(n)] <= d; assign q = m[n[2:0]]; endmodule
module t4(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q); typedef logic [2:0] i_t; logic [7:0] m [8]; always_ff @(posedge clk) m[i_t'(n)] <= d; assign q = m[n[2:0]]; endmodule
module t5(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q); localparam W = 4; logic [7:0] m [8]; always_ff @(posedge clk) m[W'(n + 6'd1)] <= d; assign q = m[n[2:0]]; endmodule
module t6(input clk, input [5:0] n, input [7:0] d, output logic [7:0] q); logic [7:0] m [8]; always_ff @(posedge clk) m[4'(n)] <= d; assign q = m[n[2:0]]; endmodule
