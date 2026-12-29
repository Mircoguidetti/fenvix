module t(input signed [1:0] n, input [4:0] s, input y, output logic [6:2] v); always_comb begin v = s; v[n] = y; end endmodule
