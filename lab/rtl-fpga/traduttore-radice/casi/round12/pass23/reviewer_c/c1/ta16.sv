
module ta16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] x; always_comb begin x=a; x+=b[7:0]; x<<=1; x^=8'h0f; x-=3; x|=8'h80; y=x; end logic [7:0] z; always_comb begin z=a[7:0]+b[7:0]; z=z<<1; z=z^8'h0f; z=z-3; z=z|8'h80; e=z; end endmodule 
