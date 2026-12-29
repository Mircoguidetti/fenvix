module t(input logic clk, input logic signed [3:0] a, input logic [3:0] b, output logic y, z, w); assign y = a inside {[-3:2]}; assign z = b inside {[-3:2]}; assign w = a inside {b, 4'd9}; endmodule
