//T v_mix
module v_mix(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 wire [31:0] n=~(a<9'd3);
 wire [31:0] w=((n>>a[4:0])>>i);
 logic [31:0] q;
 always_ff @(posedge clk) if (s) q<=w;
 assign x=q;
 assign y=s?w:q;
 assign z={w[7:0],w[31:8]};
endmodule
