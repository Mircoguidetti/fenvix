module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0][7:0] m; always_comb begin m={w}; y=0; foreach(m[k]) y = y*3+m[k]; r=0; for(int k=3;k>=0;k--) r=r*3+m[k]; end

endmodule
