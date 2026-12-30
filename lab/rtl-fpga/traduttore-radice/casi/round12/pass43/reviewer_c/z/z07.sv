module z07(input clk, input [2:0] i, input [7:0][3:0] a, input [31:0] v, output logic [3:0] y, output logic [7:0] b, output logic e); // OOB: index+1
 always_ff @(posedge clk) begin y <= a[i+1]; b <= v[i*4 +: 8]; e <= a[i][3:2] == a[i-1][1:0]; end endmodule
