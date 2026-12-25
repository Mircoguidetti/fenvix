module t_o4(input clk, input [3:0] a, input cin, output logic [4:0] c); always_comb begin c[0] = cin; for (int i=3;i>=0;i--) c[i+1] = c[i] & a[i]; end endmodule //SIM a=15,cin=1;cin=0;cin=1 -> c
