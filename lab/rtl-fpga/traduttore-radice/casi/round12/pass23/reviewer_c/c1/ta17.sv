
module ta17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] x; always_comb begin x=a; x>>>=2; x/=2; x%=5; y=x; end int z; always_comb begin z=$signed(a[7:0]); z=z>>>2; z=z/2; z=z%5; end wire [63:0] zz=64'(z); assign e=zz; endmodule 
