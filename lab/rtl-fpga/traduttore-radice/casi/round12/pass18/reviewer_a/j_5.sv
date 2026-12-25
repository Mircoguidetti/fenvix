module t_n5(input clk, input signed [7:0] a, input [15:0] l, h, output logic z); assign z = a inside {[l:h]}; endmodule
