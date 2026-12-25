//T u_mem
module u_mem(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 logic [31:0] m[4];
 always_ff @(posedge clk) m[i]<=(((~(a < 9'd3)) >> a[4:0]) >> i);
 assign x=m[0];
 assign y=m[a[1:0]];
 assign z=(((~(a < 9'd3)) >> a[4:0]) >> i);
endmodule
