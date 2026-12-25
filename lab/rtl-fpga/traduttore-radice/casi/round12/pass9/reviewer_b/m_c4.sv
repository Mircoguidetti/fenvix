module t(input clk, input [7:0][7:0] x, input [7:0] v, output logic [7:0][7:0] y, output logic [3:0] n);
  always_comb begin y = '0; n = 0; for (int i = 0; i < 8; i++) if (v[i]) begin y[n[2:0]] = x[i]; n = n + 1'b1; end end
endmodule
