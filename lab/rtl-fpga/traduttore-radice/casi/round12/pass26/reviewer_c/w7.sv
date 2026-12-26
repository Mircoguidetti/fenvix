module w7(input clk, input [7:0] a, input [6:0] n, input [99:0] b, output logic [7:0] y0, y1, y2, y3, output logic [99:0] y4, y5, output logic [31:0] y6);
always_comb begin y0 = b[n +: 8]; y1 = b[n -: 8]; y2 = b[{n, 3'b0} +: 8]; y3 = {b, a}[n +: 8]; end
always_comb begin y4 = b; y4[n +: 8] = a; y5 = b; y5[n[2:0] * 12 +: 12] = {a, 4'hf}; y6 = 0; y6[n[4:0] -: 5] = a[4:0]; end
endmodule
