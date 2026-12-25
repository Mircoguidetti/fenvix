module ic7(input clk, input [7:0] a,b, input [5:0] s, input [31:0] e, output logic [63:0] y, z, w, output logic q);
 function automatic [63:0] f(input [63:0] x); return x + 1; endfunction logic [63:0] t;
 always_comb begin t = {32{a<b}}; if (t > 64'(e)) y = t; else y = f({32{a<b}}); z = {32{a<b}}; z += {32{a==b}}; w = e * {32{a<b}}; q = 64'({32{a<b}}) > 64'(e); end
endmodule
