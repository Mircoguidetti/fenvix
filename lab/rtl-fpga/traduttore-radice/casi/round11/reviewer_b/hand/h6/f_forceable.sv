//C clk=2
module f_forceable(input clk, input [3:0] d, output [3:0] y); reg [3:0] q /*verilator forceable*/; always @(posedge clk) q <= d; assign y = q + 1; endmodule
