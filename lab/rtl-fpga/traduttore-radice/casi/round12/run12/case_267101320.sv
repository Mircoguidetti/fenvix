//C clk=2
module case_267101320(input clk, input [62:0] a0, input signed [30:0] a1, input signed [63:0] a2, input [32:0] a3, input [0:0] c, input [0:0] d, input [1:0] i, output logic [63:0] y0, output logic [0:0] y1, output logic [15:0] y2, output logic [0:0] y3, output logic signed [63:0] y4, output logic signed [15:0] y5);
 logic signed [0:0] m [4]; always_ff @(posedge clk) m[i] <= 1'(a1);
 always_ff @(posedge clk) y0 = (~(&a1));
 always_ff @(posedge clk) y1 = (a2 >= a3);
 always_comb y2 = 64'((~m[c]));
 always_comb y3 = signed'((-((|a1) >> a0[4:0])));
 always_comb y4 = ((-{32{1'((&a2))}}) >> 32);
 always_comb y5 = ((((a0 < a3) >> a0[4:0]) <= (!m[c])) < ((c >> a0[4:0]) >> 33));
endmodule
