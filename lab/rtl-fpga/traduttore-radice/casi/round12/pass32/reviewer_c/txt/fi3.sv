module t(input signed [3:0] x, input c, input [15:0] s, output logic [15:0] v); always_comb begin v = s; v[x] = c; end endmodule
