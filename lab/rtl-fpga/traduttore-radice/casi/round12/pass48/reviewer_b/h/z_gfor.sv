module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 for (genvar i=0;i<8;i++) begin : g if (i==0) assign r[i] = d[0]; else assign r[i] = g[i-1].t ^ d[i]; logic t; assign t = r[i] & e[i]; end assign q = {g[7].t, 7'b0};
endmodule
