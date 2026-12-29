module c1 #(parameter N=9)(input logic clk, input logic [7:0] a, input logic [3:0] r, c, output logic [7:0] y);
  logic [7:0] t [N][N]; logic [7:0] s [N][N];
  for (genvar i=0;i<N;i++) for (genvar j=0;j<N;j++) begin always_ff @(posedge clk) s[i][j] <= s[i][j] + a; assign t[i][j] = s[i][j] ^ 8'(i+j); end
  assign y = t[r][c];
endmodule
