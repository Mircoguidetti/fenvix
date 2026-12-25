module t(input clk, input [127:0] x, output logic [127:0] y);
  logic [7:0] a[16]; logic [7:0] tt; always_comb begin for (int i = 0; i < 16; i++) a[i] = x[8*i+:8]; for (int i = 0; i < 15; i++) for (int j = 0; j < 15 - i; j++) if (a[j] > a[j+1]) begin tt = a[j]; j[j] = a[j+1]; a[j+1] = tt;  j[j] = a[j+1]; end; for (int i = 0; i < 16; i++) y[8*i+:8] = a[i]; end
endmodule
