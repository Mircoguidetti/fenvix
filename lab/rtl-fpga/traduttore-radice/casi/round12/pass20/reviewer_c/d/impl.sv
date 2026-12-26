module t_impl(input clk, input [2:0] a, output logic [3:0] o); always_comb o = {a[0] -> a[1], a[0] <-> a[2], a[0] -> a[1] -> a[2], (a ==? 3'b1?0)}; endmodule
