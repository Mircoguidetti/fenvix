//T u_ffwire
module u_ffwire(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 wire [31:0] w=(((~(a < 9'd3)) >> a[4:0]) >> i);
 wire [31:0] v=(((~(a < 9'd3)) >> a[4:0]) >> i);
 always_ff @(posedge clk) x<=w;
 always_ff @(posedge clk) y<=v^1;
 assign z=v+w;
endmodule
