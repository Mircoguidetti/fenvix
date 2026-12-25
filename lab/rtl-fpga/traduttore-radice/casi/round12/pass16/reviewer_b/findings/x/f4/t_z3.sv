module t_z3(input signed [7:0] t, output hot); assign hot = t inside {16'd200, 16'd201}; endmodule //S t=200 //O hot //W 1
