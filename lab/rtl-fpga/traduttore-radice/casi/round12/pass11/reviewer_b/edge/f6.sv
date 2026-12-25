// top=t clocks=clk=2
module lane #(parameter int ID=0)(input clk, input [3:0][7:0] r[4], input [1:0] a, input [7:0] k, output logic [3:0][7:0] o); logic [1:0] x; assign x=a+2'(ID); always_ff @(posedge clk) for (int i=0;i<4;i++) o[i] <= r[(x+i)%4][(i+ID)&3] ^ k; endmodule
module t(input clk, input [127:0] s, input [1:0] a, input [31:0] k, output [127:0] o, output logic [127:0] rol, output logic [6:0] n, input [6:0] sh, output logic [255:0] wide, output logic [255:0] cmp);
 logic [3:0][7:0] r[4]; always_comb for (int i=0;i<4;i++) r[i]=s[32*i+:32]; logic [3:0][3:0][7:0] q; for (genvar g=0;g<4;g++) lane #(g) l(clk,r,a,k[8*g+:8],q[g]); assign o=q;
 assign rol=(s<<sh)|(s>>(8'd128-sh)); assign n=$countones(s)>127?127:$countones(s);
 always_ff @(posedge clk) begin wide <= {s,rol}+{rol,s}-256'(k)*wide; cmp<= {s,rol}>wide ? cmp+1 : $signed(cmp)>>>sh; end endmodule
