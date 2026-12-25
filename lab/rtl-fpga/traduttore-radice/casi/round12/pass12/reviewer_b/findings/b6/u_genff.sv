//T u_genff
module u_genff(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 for (genvar g=0;g<3;g++) begin:G logic [31:0] q;
 always_ff @(posedge clk)
 q<=(((~(a < 9'd3)) >> a[4:0]) >> i)+g;
 end
 assign x=G[0].q, y=G[1].q, z=G[2].q;
endmodule
