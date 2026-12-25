module ib1(input clk, input [7:0] a,b,c, output logic [63:0] y, z, w);
 assign y = 64'({{32{a<b}}, c}); assign z = 64'({32'(-32'(a<b)), c[3:0]}); assign w = {{32{a<b}}, c} + 40'd1;
endmodule
