module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0][7:0] m; logic [31:0] n; always_comb begin m=w; m[i[0]+:2]={a,b}; m[3-:1]=a; y=m; n=w; n[8*i[0]+:16]={a,b}; n[31:24]=a; r=n; end

endmodule
