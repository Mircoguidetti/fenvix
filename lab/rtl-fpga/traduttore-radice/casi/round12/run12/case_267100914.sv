//C clk=2
module case_267100914(input clk, input signed [6:0] a0, input signed [95:0] a1, input signed [0:0] a2, input [23:0] a3, input [0:0] c, input [0:0] d, input [1:0] i, output logic signed [39:0] y0, output logic signed [39:0] y1, output logic [95:0] y2, output logic [30:0] y3, output logic [7:0] y4, output logic [63:0] y5);
 logic signed [7:0] m [4]; always_ff @(posedge clk) m[i] <= 8'(a1);
 always_ff @(posedge clk) y0 = ((~(!c)) < ((c ? m[0] : (a2 <= 7'd1)) >> 8));
 always_comb y1 = d;
 always_comb y2 = (~m[1]);
 assign y3 = (!(-{c, 8'((c||d))}));
 always_ff @(posedge clk) y4 = ({2{1'(signed'((a2 >= a2)))}} >>> 8);
 always_comb y5 = {c, 32'((-(!(a1 == a3))))};
endmodule
