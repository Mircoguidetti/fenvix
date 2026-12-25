module t(input [6:0] a, output logic [3:0] y, output logic o, p, output logic [31:0] c); assign y = $countones(a); assign o = $onehot(a); assign p = $onehot0(a); assign c = $clog2(a); endmodule
