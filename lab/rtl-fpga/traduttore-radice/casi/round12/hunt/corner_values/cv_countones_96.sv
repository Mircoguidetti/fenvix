module cv_countones_96(input clk, input [95:0] a, output logic [7:0] n, output logic o, p); assign n = $countones(a); assign o = $onehot(a); assign p = $onehot0(a & {96{a[0]}}); endmodule
