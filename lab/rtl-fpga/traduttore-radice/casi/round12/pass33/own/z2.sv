module t(input signed [2:0] p, input [4:0] s, input [1:0] y, output logic [6:2] v); always_comb begin v = s; v[2'(p) +: 2] = y; end endmodule
