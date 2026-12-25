module c_inside_signed(input clk, input signed [7:0] a, output [1:0] f); assign f[0] = a inside {[-8'sd5:8'sd5]}; assign f[1] = a inside {[-5:5], -100}; endmodule
