module t(input clk, input [7:0] d, output logic [7:0] o); always_ff @(posedge clk) begin if (d[0]) begin for (int i = 0; i < 8; i++) begin if (!d[i]) break; o[i] <= d[7-i]; end end end endmodule
