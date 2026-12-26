module s(input [3:0] a, output logic signed [3:0] y); always_comb y = a; endmodule
module t_sgnout2(input clk, input [3:0] a, output logic signed [7:0] o); s u(.a(a), .y(o)); endmodule
