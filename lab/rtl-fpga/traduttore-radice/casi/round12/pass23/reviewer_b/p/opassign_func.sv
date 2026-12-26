module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[8]; logic [7:0] n[8]; logic [2:0] k,l;
function automatic logic [2:0] nx(inout logic [2:0] z); z=z+1; return z; endfunction
always_comb begin for(int z=0;z<8;z++) m[z]=a+z; k=i; m[nx(k)] += b; y={k,m[0],m[1],m[2],m[3],m[4],m[5],m[6]}; end
always_comb begin for(int z=0;z<8;z++) n[z]=a+z; l=i; l=l+1; n[l] = n[l]+b; r={l,n[0],n[1],n[2],n[3],n[4],n[5],n[6]}; end

endmodule
