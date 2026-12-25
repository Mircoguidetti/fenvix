module ll_comb_count(input clk, input [199:0] x, output logic [7:0] n, output logic [15:0] s);
  always_comb begin n = 0; s = 0; for (int i = 0; i < 200; i++) begin n = n + x[i]; if (x[i]) s = {s[14:0], s[15] ^ i[0]}; end end
endmodule
