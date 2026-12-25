//T u_two
module u_two(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 assign x=(((~(a < 9'd3)) >> a[4:0]) >> i);
 assign y=(((~(a < 9'd3)) >> a[4:0]) >> i);
 assign z=y+1;
endmodule
