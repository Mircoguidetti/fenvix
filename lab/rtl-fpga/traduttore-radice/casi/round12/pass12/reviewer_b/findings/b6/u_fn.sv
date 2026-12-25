//T u_fn
module u_fn(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 function automatic [31:0] f(input [30:0] a, input [1:0] i);
 f=(((~(a < 9'd3)) >> a[4:0]) >> i);
 endfunction
 assign x=f(a,i);
 assign y=f(a,i);
 assign z=f({22'b0,b},i);
endmodule
