module t(input signed [1:0] n, input [7:0] s, input y, output logic [7:0] v); always_comb begin v = s; v[n] = y; end endmodule
