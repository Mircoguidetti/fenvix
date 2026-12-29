module t(input logic [15:0] a, output logic [4:0] n, output logic [15:0] r); always_comb begin n = 0; r = a; repeat (4) begin if (r[15:12] == 0) begin r = r << 4; n = n + 4; end end end endmodule
