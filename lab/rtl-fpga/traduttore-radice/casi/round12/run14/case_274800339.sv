//C clk=2
module case_274800339(input clk, input [30:0] a0, input [8:0] a1, input [15:0] a2, input [63:0] a3, input [0:0] c, input [0:0] d, input [1:0] i, output logic [63:0] y0, output logic signed [95:0] y1, output logic [31:0] y2, output logic [63:0] y3, output logic [31:0] y4, output logic [0:0] y5);
 logic [0:0] m [4]; always_ff @(posedge clk) m[i] <= 1'(a1);
 always_ff @(posedge clk) y0 = (&a1);
 always_ff @(posedge clk) y1 = ({3{1'({2{1'((a2 <= a1))}})}} << 16);
 always_comb y2 = (((!c) != ((a3 < a0) >= m[0])) >> i);
 always_ff @(posedge clk) y3 = (d ? ((a1 << i) ^~ {32{1'(c)}}) : ((a1 << i) > (a1 != a1)));
 assign y4 = (((~(a0 < 9'd3)) >> a0[4:0]) >> i);
 always_ff @(posedge clk) y5 = ((((^a0) >> a0[4:0]) + m[i]) | ((c >>> i) * (~(a0 != a3))));
endmodule
