module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
task automatic wr(output logic [7:0] x, output logic [2:0] k, input logic [7:0] q); x=q; k=q[2:0]; endtask
logic [7:0] m[8]; logic [2:0] k; logic [7:0] n[8];
always_comb begin for(int z=0;z<8;z++) m[z]=z; k=i; wr(m[k],k,a); y={k,m[0],m[1],m[2],m[3],m[4],m[5],m[6]}; end
always_comb begin for(int z=0;z<8;z++) n[z]=z; n[i]=a; r={a[2:0],n[0],n[1],n[2],n[3],n[4],n[5],n[6]}; end

endmodule
