//--- i1
module t(input clk, input [1:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) m[i + 4 + j] <= d; assign o = m[j]; endmodule
//--- i2
module t(input clk, input [1:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) m[(i + 4) + (j + 0)] <= d; assign o = m[j]; endmodule
//--- i3
module t(input clk, input [1:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) if (i == 0 && j == 1) m[i + 4 + j] <= d; assign o = m[j]; endmodule
//--- i4
module t(input clk, input [1:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) m[2'(i + j) + 4] <= d; assign o = m[j]; endmodule
//--- i5
module t(input clk, input [1:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) if (j == 0) m[i + 4 + j] <= d; assign o = m[j]; endmodule
//--- i6
module t(input clk, input [1:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) if (3'(i) + j < 4) m[(i + 4) + j] <= d; assign o = m[j]; endmodule
//--- i7
module t(input clk, input [1:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) if (j == 0) m[(i | 4) | j] <= d; assign o = m[j]; endmodule
//--- i8
module t(input clk, input [1:0] i, input [2:0] j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) if (j < 1) m[(i ^ 4) ^ j] <= d; assign o = m[j[1:0]]; endmodule
//--- i9
module t(input clk, input [1:0] i, input [2:0] j, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) if (j < 2 && i == 0) m[(i + 4) + j] <= d; assign o = m[j[1:0]]; endmodule
//--- i10
module t(input clk, input [2:0] i, input [2:0] j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) if (j < 2 && i < 3) m[(i + 8) + j] <= d; assign o = m[j]; endmodule
//--- i11
module t(input clk, input [2:0] i, input [2:0] j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) if (j < 2 && i < 3) m[(i + 8) + j].x <= d; assign o = m[j]; endmodule
