//T v_swap
module v_swap(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 wire [31:0] n=~(a<9'd3);
 logic [31:0] t;
 always_comb begin t=((n>>a[4:0])>>i);
 x=t;
 t=t^b;
 y=t;
 t=((n>>a[4:0])>>i);
 z=t;
 end
endmodule
