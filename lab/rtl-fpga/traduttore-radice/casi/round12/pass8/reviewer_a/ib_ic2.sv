module ic2(input clk, input [7:0] a,b,c, output logic [63:0] y, z, output logic [127:0] w);
 always_comb begin if ({32{a<b}} == 32'hffffffff && c > 3) y = 64'(signed'({32{a<b}})); else y = 64'(signed'(~32'(a==c))) >> 3; z = 64'({32{a<b}} | 32'(c)); w = 128'({32{a<b}} & ~32'(c==b)); end
endmodule
