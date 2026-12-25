//T u_st
module u_st(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 typedef struct packed {logic [31:0] p,q;} t;
 t r;
 always_ff @(posedge clk) begin r.p<=(((~(a < 9'd3)) >> a[4:0]) >> i);
 r.q<=r.p;
 end
 assign x=r.p, y=r.q;
 assign z=0;
endmodule
