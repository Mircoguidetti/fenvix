//T v_inst
module v_inst(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
  sub u(a,i,x);
 sub v(a,i,y);
 sub w({22'b0,b},i,z);
endmodule
module sub(input [30:0] a, input [1:0] i, output [31:0] y);
 wire [31:0] n=~(a<9'd3);
 assign y=((n>>a[4:0])>>i);
endmodule
