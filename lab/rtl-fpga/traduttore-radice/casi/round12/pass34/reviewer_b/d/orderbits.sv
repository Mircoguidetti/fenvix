module t(input logic clk, input logic [0:15] a, input logic [3:0] i, output logic [0:7] y, output logic [7:0] z, output logic [0:3][7:0] w, output logic [15:0] v);
 always_ff @(posedge clk) begin y <= a[i[2:0] +: 8]; z <= a[(8 + i[2:0]) -: 8]; w[i[1:0]] <= a[4:11]; w[i[3:2]][5:2] <= a[12:15]; v[i -: 1] <= a[0]; end
endmodule
