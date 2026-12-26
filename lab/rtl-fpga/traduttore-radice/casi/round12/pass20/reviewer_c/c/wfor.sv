module t_wfor(input clk, input [7:0] a, output logic [3:0] o); always_comb begin o = 0; for (int i = 7; i >= 0; i--) begin if (a[i]) begin o = i[3:0]; break; end end end endmodule
