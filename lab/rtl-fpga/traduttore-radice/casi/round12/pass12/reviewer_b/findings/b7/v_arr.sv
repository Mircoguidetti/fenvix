//T v_arr
module v_arr(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 wire [31:0] n=~(a<9'd3);
 logic [31:0] r[3];
 assign r[0]=((n>>a[4:0])>>i);
 assign r[1]=((n>>a[4:0])>>i)>>1;
 assign r[2]=b;
 assign x=r[0], y=r[1];
 assign z=r[i];
endmodule
