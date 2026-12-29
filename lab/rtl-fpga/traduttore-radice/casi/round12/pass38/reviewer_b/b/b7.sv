module b7s(output logic [3:0] y, input [3:0] d); assign y = ~d; endmodule
module b7(input clk, input [3:0] d, output logic [3:0] q, output [3:0] y, output w); logic [3:0] h; b7s u(.y(y), .d(h)); always_ff @(posedge clk) h <= d; always_ff @(posedge clk) q <= u.y ^ d; assign w = clk;
endmodule
