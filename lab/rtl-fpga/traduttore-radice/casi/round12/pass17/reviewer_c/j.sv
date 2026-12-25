//--- j1
module t(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[i*16 + j + k] <= d; assign o = m[j]; endmodule
//--- j2
module t(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[(i<<4) + j + k] <= d; assign o = m[j]; endmodule
//--- j3
module t(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[i*16 + (j + k)] <= d; assign o = m[j]; endmodule
//--- j4
module t(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[16 + j + k] <= d; assign o = m[j]; endmodule
//--- j5
module t(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output logic [15:0] o); always_ff @(posedge clk) o[i*16 + j + k] <= d[0]; endmodule
//--- j6
module t(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[j + k + 16*i] <= d; assign o = m[j]; endmodule
//--- j7
module t(input clk, input [1:0] i, input [2:0] j, k, input [7:0] d, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[(i*16 | j) + k] <= d; assign o = m[j]; endmodule
//--- j8
module t(input clk, input [4:0] i, input [2:0] j, k, input [7:0] d, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[(i & 16) + j + k] <= d; assign o = m[j]; endmodule
//--- j9
module t(input clk, input [4:0] i, input [2:0] j, k, input [7:0] d, output logic [7:0] o); logic [7:0] m [16]; always_ff @(posedge clk) m[(j + k) + (i ? 16 : 0)] <= d; assign o = m[j]; endmodule
//--- j10
module t(input clk, input [1:0] pg, input [2:0] row, input [1:0] col, input [7:0] d, output logic [7:0] o); localparam PAGE = 32; logic [7:0] m [32]; always_ff @(posedge clk) m[pg*PAGE + row*4 + col] <= d; assign o = m[{row, col}]; endmodule
