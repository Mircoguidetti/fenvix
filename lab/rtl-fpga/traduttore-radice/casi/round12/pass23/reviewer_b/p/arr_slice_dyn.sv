module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[0:7]; logic [7:0] n[0:1]; always_comb begin foreach(m[k]) m[k]=a+k; n=m[i[1:0]+:2]; y={n[0],n[1]}; r={8'(a+i[1:0]),8'(a+i[1:0]+1)}; end

endmodule
