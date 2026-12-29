module cell_(input logic clk, input logic [7:0] a, output logic [7:0] q, z); always_ff @(posedge clk) q <= a; assign z = q + 1; endmodule
module c2 #(parameter N=9)(input logic clk, input logic [7:0] a, input logic [3:0] r, c, output logic [7:0] y);
  logic [7:0] h [N][N+1]; logic [7:0] s [N][N]; for (genvar i=0;i<N;i++) begin assign h[i][0] = a; for (genvar j=0;j<N;j++) cell_ u(clk, h[i][j], h[i][j+1], s[i][j]); end
  always_ff @(posedge clk) y <= s[r][c];
endmodule
