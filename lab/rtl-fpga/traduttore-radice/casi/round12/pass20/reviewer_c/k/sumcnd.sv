module t_sumcnd(input clk, input [7:0] a, output logic [7:0] o); logic [3:0] f [2]; assign f[0] = a[3:0]; assign f[1] = a[7:4]; assign o = a[0] ? f.sum() : 8'd1; endmodule
