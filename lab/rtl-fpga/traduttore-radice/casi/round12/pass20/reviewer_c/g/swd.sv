module t_swd(input clk, input [7:0] a, output logic [7:0] o); localparam [3:0] K = 4'hc; always_comb begin o = 0; for (int i=0;i<5;i++) if (K[i]) o[i] = a[i]; end endmodule
