module t_upsel(input clk, input [0:15] a, input [2:0] i, output logic [3:0] o, output logic [0:15] q);
 assign o = a[i +: 4]; always_ff @(posedge clk) begin q[i +: 4] <= a[3:6]; q[15-i -: 2] <= a[0:1]; end endmodule
