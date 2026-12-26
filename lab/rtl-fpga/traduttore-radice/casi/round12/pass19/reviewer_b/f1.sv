// how many requests are active: for the standard (7.12.3) the result has the type of an element, here one bit
module t_sum1(input clk, input [7:0] req, output logic [3:0] n); logic v [8]; always_comb begin for (int i = 0; i < 8; i++) v[i] = req[i]; n = v.sum(); end endmodule
module t_sum2(input clk, input rst, input [7:0] d, output logic [9:0] avg); logic [7:0] w [4]; always_ff @(posedge clk) if (rst) w <= '{default: 0}; else w <= '{d, w[0], w[1], w[2]}; assign avg = w.sum() >> 2; endmodule
module t_sum3(input clk, input [15:0] d, output logic hi, output logic [7:0] p); logic [3:0] w [4]; always_comb begin for (int i = 0; i < 4; i++) w[i] = d[i*4 +: 4]; hi = w.sum() > 20; p = w.product(); end endmodule
module t_sum4(input clk, input [15:0] d, output logic [7:0] p); logic [3:0] w [4]; always_comb begin for (int i = 0; i < 4; i++) w[i] = d[i*4 +: 4]; p = w.sum(); end endmodule
module t_sum5(input clk, input [15:0] d, output logic [7:0] p); logic signed [3:0] w [4]; always_comb begin for (int i = 0; i < 4; i++) w[i] = d[i*4 +: 4]; p = w.sum(); end endmodule
module t_sum6(input clk, input [15:0] d, output logic [7:0] p); logic [3:0] w [4]; always_comb begin for (int i = 0; i < 4; i++) w[i] = d[i*4 +: 4]; p = w.sum() with (8'(item)); end endmodule
module t_sum7(input clk, input [15:0] d, output logic [7:0] p); logic [3:0] w [4]; always_comb begin for (int i = 0; i < 4; i++) w[i] = d[i*4 +: 4]; p = {4'b0, w.sum()}; end endmodule
