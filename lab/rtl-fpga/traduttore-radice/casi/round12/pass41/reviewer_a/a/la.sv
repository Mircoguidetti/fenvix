module la1(input logic clk, input logic [14:0] a, input logic d, output logic q); logic m [20000]; always_latch if (!clk) m[a] = d; always_ff @(posedge clk) q <= m[a]; endmodule
module la2(input logic clk, input logic [15:0] a, input logic d, w, output logic q); logic m [65536]; always_latch if (!clk && w) m[a] = d; assign q = m[~a]; endmodule
module la3(input logic clk, input logic [14:0] a, input logic [1:0] d, output logic [1:0] q); logic [1:0] m [20000], n [20000]; always_comb begin n = m; n[a] = d; end always_ff @(posedge clk) m <= n; assign q = m[a]; endmodule
module la4(input logic clk, input logic [14:0] a, input logic d, output logic q); logic m [20000]; always_ff @(posedge clk) begin m[a] = d; q <= m[a ^ 1]; end endmodule
