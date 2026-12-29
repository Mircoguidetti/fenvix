module t(input logic clk, input logic [3:0] a, output logic y, z); assign y = a inside {4'b1?0?, [4'd2:4'd3]}; assign z = a ==? 4'b1x0x; endmodule
