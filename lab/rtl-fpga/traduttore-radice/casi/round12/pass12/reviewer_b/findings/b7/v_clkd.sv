//T v_clkd
module v_clkd(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 wire [31:0] n=~(a<9'd3);
 wire e=((n>>a[4:0])>>i)>32'hffff;
 wire g=clk&e;
 always_ff @(posedge g) x<=b;
 always_ff @(posedge clk) if (e) y<=b;
 assign z=e;
endmodule
