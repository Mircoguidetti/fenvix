module big3(input clk, input [1023:0] a, input [9:0] s, output logic [1023:0] y);
  logic [1023:0] t;
  always_comb begin for (int i = 0; i < 1024; i += 2) t[i] = a[i]; for (int i = 1; i < 1024; i += 2) t[i] = t[i-1] ^ a[i]; y = t; end
endmodule
