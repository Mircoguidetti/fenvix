//C clk=2
module case_612000045(input logic clk, rst_n, en, input logic [1:0] x, z, input logic [3:0] v, input logic [2:0] s, output logic [1:0] y0, output logic [1:0] y1, output logic [1:0] y2);
logic [1:0] g0 [0:1][0:3], g0d [0:2][0:2]; for (genvar i=0;i<2;i++) assign g0[i][0] = i[0] ? x : z; for (genvar j=0;j<3;j++) assign g0d[0][j] = v[j] ? x : z;
for (genvar i=0;i<2;i++) for (genvar j=0;j<3;j++) always_ff @(negedge clk or negedge rst_n) if (!rst_n) begin g0[i][j+1] <= 0; g0d[i+1][j] <= '1; end else begin g0[i][j+1] <= g0[i][j] & g0d[i][j]; g0d[i+1][j] <= (g0d[i][j] > g0[i][j] ? g0d[i][j] : g0[i][j]); end
logic [8:0] b2; assign b2[1:0] = 2'({x, v, z});
always_ff @(posedge clk) begin b2[8 -: 6] <= b2[8 -: 6] + 1; end
logic [1:0] h4 [0:3];
always_comb begin h4[0] = x; if (s[1]) h4[0] = z; end
for (genvar i=0;i<3;i++) always_ff @(posedge clk) if (en) begin h4[i+1] <= h4[i] & z; end
assign y0 = g0[s%2][3] ^ g0d[2][s%3];
assign y1 = 2'(b2);
assign y2 = h4[3];
endmodule
