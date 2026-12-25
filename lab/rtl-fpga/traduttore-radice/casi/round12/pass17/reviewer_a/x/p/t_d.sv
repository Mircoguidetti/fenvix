module t_d(input clk, input [7:0] a, output logic [7:0] o); task tk(input int k); o[k] <= a[k[2:0]]; endtask always_ff @(posedge clk) for (int i = 0; i < 9; i++) tk(i); endmodule
