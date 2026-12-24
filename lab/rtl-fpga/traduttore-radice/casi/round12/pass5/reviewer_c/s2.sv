module s2(input clk, input [255:0] a, b, output logic [256:0] c, output logic [255:0] s);
  always_comb begin c[0] = 0; for (int i = 0; i < 256; i++) begin s[i] = a[i] ^ b[i] ^ c[i]; c[i+1] = a[i] & b[i] | c[i] & (a[i] | b[i]); end end
endmodule
