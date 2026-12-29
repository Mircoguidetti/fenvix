module t(input [15:0] a, input signed [3:0] m, input [2:0] n, input c, output logic [15:0] y); always_comb begin y = 0; y[$signed(a[3:0])] = 1; end endmodule
