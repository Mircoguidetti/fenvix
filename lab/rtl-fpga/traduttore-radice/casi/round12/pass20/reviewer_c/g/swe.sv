module t_swe(input clk, input [7:0] a, output logic [7:0] o); localparam [3:0] K [3] = '{1,2,3}; always_comb begin o = 0; for (int i=0;i<4;i++) if (K[i] == 0) o[i] = a[i]; end endmodule
