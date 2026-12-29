module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] w = 4'd7; wire [3:0] z; s u(clk, z); assign w = z; assign y = w; endmodule
