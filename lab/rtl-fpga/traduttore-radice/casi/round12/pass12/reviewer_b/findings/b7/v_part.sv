//T v_part
module v_part(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 wire [31:0] n=~(a<9'd3);
 assign {x[15:0],y[31:16]}=((n>>a[4:0])>>i);
 assign x[31:16]=16'(((n>>a[4:0])>>i)>>16);
 assign y[15:0]=16'(((n>>a[4:0])>>i));
 assign z=0;
endmodule
