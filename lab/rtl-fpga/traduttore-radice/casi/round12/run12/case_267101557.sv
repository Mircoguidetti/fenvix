//C clk=2
module case_267101557(input clk, input signed [39:0] a0, input signed [16:0] a1, input signed [95:0] a2, input [16:0] a3, input [0:0] c, input [0:0] d, input [1:0] i, output logic signed [7:0] y0, output logic signed [31:0] y1, output logic signed [32:0] y2, output logic signed [7:0] y3, output logic signed [31:0] y4, output logic signed [63:0] y5);
 logic [0:0] m [4]; always_ff @(posedge clk) m[i] <= 1'(a1);
 always_comb y0 = (-((c ? a0 : (a3 >= a0)) ^~ (~a0)));
 assign y1 = (((-m[c]) >> i) >>> 31);
 assign y2 = (-(~(a1 < a1)));
 assign y3 = c;
 always_comb y4 = (~$clog2(a3));
 always_comb y5 = (((a2 / 8'sd5) + (~m[0])) / 3);
endmodule
