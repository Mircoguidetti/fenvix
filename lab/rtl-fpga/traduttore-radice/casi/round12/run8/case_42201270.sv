//C clk=2
module case_42201270(input clk, input rst, input [3:0] we, input [2:0] a, input [2:0] b, input [39:0] d, input [39:0] e, output [39:0] q, output [39:0] p, output reg [39:0] t, output [39:0] x);
  reg [39:0] m0 [0:4];
  integer i, j;
  always @(posedge clk) begin if (we[1]) m0[a^b][0 +: 13] <= (d[12:0]^e[12:0]); end
  always @(negedge clk) begin case (we[1:0]) 0: m0[1][21:19] <= e[21:19]; 1, 2: m0[(a+3'd1)][21:19] <= (d[21:19]^e[21:19]); default: ; endcase end
  always @(negedge clk) begin if (d[0]) begin m0[a^b][39:22] <= d[39:22]; m0[1][39:22] <= d[39:22]; end end
  always @(negedge clk) begin for (i = 0; i < 5; i = i + 1) if (we[i%4]) m0[i][11:0] <= (d[11:0]^e[11:0]); if (d[0]) begin m0[a^b][11:0] <= ~e[11:0]; m0[a^b][11:0] <= e[11:0]; end for (i = 0; i < 5; i = i + 1) if (we[i%4]) m0[i][11:0] <= e[11:0]; end
  always @(posedge clk) begin if (we[2]) m0[a][39:12] <= d[39:12]; end
  assign q = m0[a^b]; assign p = m0[a] ^ m0[a];
  always @(posedge clk) t <= m0[2];
  assign x = (m0[0] << 0) ^ (m0[1] << 1) ^ (m0[2] << 2) ^ (m0[3] << 3) ^ (m0[4] << 4);
endmodule
