// byte enables from size and address, for two ports; then a check of them
module t(input clk, input [1:0][2:0] a, input [1:0][1:0] sz, input [1:0][63:0] d, output logic [1:0][7:0] be, output logic [1:0][63:0] q, output logic [1:0] mis);
  always_comb for (int p = 0; p < 2; p++) begin be[p] = '0; for (int b = 0; b < (1 << sz[p]); b++) be[p][3'(a[p] + b)] = 1'b1; q[p] = d[p] << {a[p], 3'b0}; mis[p] = ^be[p]; end
endmodule
