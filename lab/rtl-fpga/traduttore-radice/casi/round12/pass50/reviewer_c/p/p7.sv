// it starts from -8
module p7 (input logic [3:0][3:0] l, input logic [3:0][7:0] s, output logic [31:0] b);
  int p; always_comb begin b = '0; p = -8; for (int i = 0; i < 4; i++) begin b[p +: 8] = s[i]; p = p + l[i]; end end
endmodule
