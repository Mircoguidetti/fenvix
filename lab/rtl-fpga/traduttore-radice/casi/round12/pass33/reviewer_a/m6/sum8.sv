module t(input clk, input [7:0][11:0] d, output logic hit); logic [14:0] s; always_comb begin s = 0; for (int i=0;i<8;i++) s += d[i]; end always_ff @(posedge clk) hit <= s == 15'd800; endmodule
