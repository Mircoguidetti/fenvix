module e5(input clk, input [7:0] a, b, input signed [15:0] s, input [1:0] i, input [1:0][7:0] p, output logic [7:0] y0, output logic [15:0] y1, output [7:0] y2, y3, y4, output logic [7:0] y5, output logic [31:0] y6);
 localparam Z = 0; logic [7:0] m [4]; always_ff @(posedge clk) m[i] <= a & 3;
 assign y2 = {a} / a;
 always_comb y0 = (a & b) / (b & a);
 always_comb y1 = s / s;
 assign y3 = m[i] / m[i];
 assign y4 = p[i[0]] / p[i[0]];
 always_ff @(posedge clk) y5 <= (a + 8'(Z)) / a;
 always_ff @(posedge clk) for (int k = 0; k < 2; k++) y6[k*16 +: 16] <= 16'(p[k] / p[k]);
endmodule
