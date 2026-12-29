//C clk=2
module case_612000030(input logic clk, rst_n, en, input logic [1:0] x, z, input logic [3:0] v, input logic [2:0] s, output logic [1:0] y0, output logic [1:0] y1);
logic [4:0] b0; assign b0[1:0] = 2'({x, v, z});
always_ff @(posedge clk) begin b0[4 -: 2] <= b0 >> 1; end
logic [1:0] g2 [0:1][0:3], g2d [0:2][0:2]; for (genvar i=0;i<2;i++) assign g2[i][0] = i[0] ? x : z; for (genvar j=0;j<3;j++) assign g2d[0][j] = v[j] ? x : z;
for (genvar i=0;i<2;i++) for (genvar j=0;j<3;j++) always_ff @(negedge clk) begin g2[i][j+1] <= (en ? g2[i][j] : g2d[i][j]); g2d[i+1][j] <= (g2d[i][j] > g2[i][j] ? g2d[i][j] : g2[i][j]); end
assign y0 = 2'(b0 >> s);
assign y1 = g2[s%2][3] ^ g2d[2][s%3];
endmodule
