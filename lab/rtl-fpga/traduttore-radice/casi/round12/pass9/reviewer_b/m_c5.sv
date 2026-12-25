module t(input clk, input [3:0][7:0] x, input [3:0] v, output logic [3:0][7:0] acc, output logic [3:0][8:0] s, output logic any);
  logic [3:0][8:0] tmp; always_comb begin any = 0; for (int i = 0; i < 4; i++) begin tmp[i] = {1'b0, x[i]} + {1'b0, acc[i]}; if (tmp[i][8]) begin tmp[i][7:0] = 8'hff; any = 1; end s[i] = tmp[i]; end end
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) if (v[i]) acc[i] <= tmp[i][7:0];
endmodule
