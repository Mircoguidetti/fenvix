//T v_ffs
module v_ffs(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 wire [31:0] n=~(a<9'd3);
 always_ff @(posedge clk) x<=((n>>a[4:0])>>i);
 always_ff @(posedge clk) y<=((n>>a[4:0])>>i);
 always_ff @(posedge clk) z<=((n>>a[4:0])>>i)+1;
endmodule
