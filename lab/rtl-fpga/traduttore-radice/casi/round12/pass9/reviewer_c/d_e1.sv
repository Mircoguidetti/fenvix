module e1(input clk, rst_n, input [7:0] a, input [2:0] i, output logic [7:0] v, output logic [15:0] w, output logic [7:0] q);
 always @(posedge clk) begin v[3:0] = a[3:0]; v[7:4] <= v[3:0] + a[7:4]; if (a[0]) v[1] = ~v[1]; end
 always @(posedge clk) begin w[0] = a[7]; for (int k=1;k<16;k++) if (k%2==0) w[k] = w[k-1] ^ a[k/2]; else w[k] <= w[k-1]; end
 always @(posedge clk) q <= v ^ w[7:0];
endmodule
