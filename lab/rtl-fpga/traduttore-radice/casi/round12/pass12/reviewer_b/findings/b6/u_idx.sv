//T u_idx
module u_idx(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 logic [31:0] m[4];
 always_ff @(posedge clk) m[2'((((~(a < 9'd3)) >> a[4:0]) >> i)>>30)]<=b;
 assign x=m[1];
 assign y=m[2'((((~(a < 9'd3)) >> a[4:0]) >> i)>>30)];
 assign z=m[3];
endmodule
