module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0] f[4]; always_comb begin f='{default:0}; f[i[1:0]]=a; f[j[1:0]]=f[j[1:0]]+b; y={f[0],f[1],f[2],f[3]}; end logic [15:0] g; always_comb begin g=0; g[4*i[1:0]+:4]=a; g[4*j[1:0]+:4]=g[4*j[1:0]+:4]+b; r={g[3:0],g[7:4],g[11:8],g[15:12]}; end

endmodule
