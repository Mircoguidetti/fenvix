module pe #(parameter int X=0, Y=0, W=16)(input clk, rst, input [W-1:0] a, b, input [3:0] cfg, output logic [W-1:0] ao, bo, output logic [31:0] acc);
 wire [3:0] sel = cfg & 4'(X*Y%3); always_ff @(posedge clk) if (rst) begin ao<=0; bo<=0; acc<=0; end else begin ao<=a; bo<=b; acc <= acc + a*b + b[sel +: 4] + a[X%16]; end endmodule
module g(input clk, rst, input [16*16-1:0] a, b, input [3:0] cfg, output [31:0] o);
 wire [15:0] h [16][17]; wire [15:0] v [17][16]; wire [31:0] acc [16][16]; 
 for (genvar i=0;i<16;i++) begin assign h[i][0]=a[i*16+:16]; assign v[0][i]=b[i*16+:16]; for (genvar j=0;j<16;j++) pe #(i,j) u(clk,rst,h[i][j],v[i][j],cfg,h[i][j+1],v[i+1][j],acc[i][j]); end
 logic [31:0] s; always_comb begin s=0; for (int i=0;i<16;i++) for (int j=0;j<16;j++) s ^= acc[i][j]; end assign o=s; endmodule
