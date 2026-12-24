module written_all(input clk, input p, input q, input r, input [7:0] a, input [7:0] d, output reg [7:0] y, output reg [7:0] z, output reg [7:0] n);
  reg [7:0] t [2][3], u [4], k [5]; initial n = 0;
  always @* begin for (int i = 0; i < 2; i++) for (int j = 0; j < 3; j++) t[i][j] = d + i * 3 + (j ^ a[7:5]); y = t[a[0]][a[2:1]]; end
  always @(posedge clk) if (p) begin n <= n + 1; if (q) begin u[0] = d; u[1] = d + 1; u[2] = ~d; u[3] = d * 3; n[7] <= d[0]; if (r) begin n[6] <= d[1]; z <= u[a[1:0]]; end end end
endmodule
