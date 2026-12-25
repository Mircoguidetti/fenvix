module t_n1(input clk, input signed [7:0] a, output logic z); assign z = a inside {16'd240}; endmodule
module t_n2(input clk, input signed [7:0] a, output logic z); assign z = a inside {[16'd240:16'd250]}; endmodule
module t_n3(input clk, input signed [7:0] a, output logic z); assign z = a inside {16'd240, 3}; endmodule
module t_n4(input clk, input signed [7:0] a, output logic z); assign z = a inside {[16'd240:16'd250], 3}; endmodule
module t_n5(input clk, input signed [7:0] a, input [15:0] l, h, output logic z); assign z = a inside {[l:h]}; endmodule
module t_n6(input clk, input signed [7:0] a, output logic z); assign z = a inside {[16'd240:$]}; endmodule
module t_n7(input clk, input signed [7:0] a, output logic z); localparam logic [15:0] L = 240, H = 250; assign z = a inside {[L:H]}; endmodule
module t_n8(input clk, input signed [7:0] a, output logic z); assign z = a inside {8'hf0, 0}; endmodule
module t_n9(input clk, input signed [7:0] a, output logic z); always_comb case (a) inside 8'hf0: z = 1; 0: z = 1; default: z = 0; endcase endmodule
module t_na(input clk, input signed [7:0] a, output logic z); assign z = a inside {8'hf0, 8'h01}; endmodule
module t_nb(input clk, input signed [7:0] a, output logic z); always_comb case (a) 8'hf0: z = 1; 0: z = 1; default: z = 0; endcase endmodule
module t_nc(input clk, input signed [7:0] a, output logic z); assign z = a inside {8'hf0, [0:3]}; endmodule
module t_nd(input clk, input [7:0] a, output logic z); assign z = a inside {8'hf0, [0:3], -1}; endmodule
module t_ne(input clk, input signed [7:0] a, output logic z); logic [7:0] r = 8'hf0; assign z = a inside {r, 3}; endmodule
module t_nf(input clk, input [7:0] a, output logic z); assign z = a inside {-8'sd16, 3}; endmodule
