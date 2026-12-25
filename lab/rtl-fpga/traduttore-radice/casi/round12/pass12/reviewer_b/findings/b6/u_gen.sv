//T u_gen
module u_gen(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 logic [31:0] w[3];
 for (genvar g=0;g<3;g++) assign w[g]=(((~(a < 9'd3)) >> a[4:0]) >> g);
 assign x=w[0], y=w[1], z=w[2];
endmodule
