module rf_inside(input clk, input [7:0] a, b, output q, r, s); assign q = a inside {[8'd3:8'd9], 8'h4?, 8'd201}; assign r = !(a inside {[b:8'd200]}); assign s = $signed(a) inside {[-3:3]}; endmodule
