//T u_ifc
module u_ifc(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 wire [31:0] w=(((~(a < 9'd3)) >> a[4:0]) >> i);
 always_ff @(posedge clk) if (w[31]) x<=b; else x<=a;
 always_comb begin y=b;
 if (w[30])
 y=1;
 end
 assign z=0;
endmodule
