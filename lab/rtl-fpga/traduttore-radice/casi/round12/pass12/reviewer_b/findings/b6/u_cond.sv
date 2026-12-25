//T u_cond
module u_cond(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 always_comb begin x=0;
 y=0;
 if ((((~(a < 9'd3)) >> a[4:0]) >> i) > 32'hffff)
 begin x=1;
 end
 case ((((~(a < 9'd3)) >> a[4:0]) >> i))
 32'hffffffff: y=1;
 default: y=2;
 endcase
 end
 assign z=0;
endmodule
