//T u_ffs
module u_ffs(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 always_ff @(posedge clk) x<=(((~(a < 9'd3)) >> a[4:0]) >> i);
 always_ff @(posedge clk) y<=(((~(a < 9'd3)) >> a[4:0]) >> i);
 always_ff @(posedge clk) z<=(((~(a < 9'd3)) >> a[4:0]) >> i)+1;
endmodule
