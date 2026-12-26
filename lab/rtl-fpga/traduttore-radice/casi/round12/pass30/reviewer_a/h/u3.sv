module u3(input clk, input [2:0] i, input [15:0] a, output logic [0:15] y, output logic [15:0] z, output logic [3:0] w);
  logic [0:3][3:0] g; logic [-2:5] h;
  always_ff @(posedge clk) begin y[i +: 4] <= a[i*2 -: 3]; z[i*2 + 3 -: 4] <= y[i -: 2]; g[i[1:0]][i[2:1] +: 2] <= a[3:2]; h[i - 2] <= a[i]; w <= g[1] ^ h[-1 +: 4]; end
endmodule
