//C clk=2
module case_267100733(input clk, input signed [32:0] a0, input [30:0] a1, input [47:0] a2, input [7:0] a3, input [0:0] c, input [0:0] d, input [1:0] i, output logic signed [32:0] y0, output logic signed [15:0] y1, output logic [63:0] y2, output logic signed [63:0] y3, output logic [63:0] y4, output logic signed [39:0] y5);
 logic [7:0] m [4]; always_ff @(posedge clk) m[i] <= 8'(a1);
 always_ff @(posedge clk) y0 = ({c, 32'((d ? (a2 > a3) : (c&&d)))} << a0[4:0]);
 always_comb y1 = ((-(a0 != (a3 != 8'd1))) ^ {c, 8'((!a3))});
 assign y2 = (-{32{1'(16'((&a2)))}});
 assign y3 = (~(!{2{1'((c||d))}}));
 always_ff @(posedge clk) y4 = {3{1'((c ? 32'(a1) : (a3 * (a1 < 48'd3))))}};
 always_comb y5 = (d ? (-(~(a2 == 31'd1))) : ($countones(a0) * (d ? a3 : c)));
endmodule
