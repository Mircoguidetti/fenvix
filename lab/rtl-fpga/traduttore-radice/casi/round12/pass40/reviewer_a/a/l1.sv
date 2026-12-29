module l1(input logic clk, we, input logic [14:0] a, input logic d, output logic q); logic m[16400]; always_latch if (we) m[a] = d; assign q = m[a]; endmodule
module l2(input logic clk, we, input logic [14:0] a, input logic d, output logic q); logic m[16400]; always_latch if (!clk) m[5] = d; always_ff @(posedge clk) q <= m[5]; endmodule
module l3(input logic clk, we, input logic [3:0] a, input logic [3:0] d, output logic [3:0] q); logic [3:0] m[16384]; always_latch if (!clk && we) m[14'(a)] = d; always_ff @(posedge clk) q <= m[14'(a)]; endmodule
module l4(input logic clk, we, input logic [3:0] a, input logic [3:0] d, output logic q); logic m[16400]; always_latch if (!clk && we) m[15'(a)] = d[0]; always_ff @(posedge clk) q <= m[15'(a)]; endmodule
module l5(input logic clk, we, input logic [3:0] a, input logic [3:0] d, output logic q); logic m[16400]; always_comb if (we) m[7] = d[0]; assign q = m[7] ^ d[1]; endmodule
