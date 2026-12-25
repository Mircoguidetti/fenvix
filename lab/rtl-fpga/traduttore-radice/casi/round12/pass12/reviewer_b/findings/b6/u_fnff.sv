//T u_fnff
module u_fnff(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 function automatic [31:0] f(input [30:0] a, input [1:0] i);
 logic [31:0] t;
 t=(((~(a < 9'd3)) >> a[4:0]) >> i);
 return t;
 endfunction
 always_ff @(posedge clk) begin x<=f(a,i);
 y<=f(a,2'd1);
 end
 always_comb begin z=f(a,i);
 end
endmodule
