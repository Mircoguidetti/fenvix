module t_p3(input clk, input [2:0] a, output logic [3:0] n); logic [2:0] k; always_comb begin k = a; n = 0; repeat (k) begin k = k - 1; n = n + 1; end end endmodule //SIM a=5;a=7 -> n
