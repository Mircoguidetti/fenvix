//T v_st
module v_st(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 wire [31:0] n=~(a<9'd3);
 typedef struct packed {logic [31:0] p,q;} t;
 t r;
 assign r.p=((n>>a[4:0])>>i);
 assign r.q=((n>>a[4:0])>>i)^b;
 assign x=r.p, y=r.q;
 assign z=r.p+r.q;
endmodule
