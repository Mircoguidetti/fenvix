module t(input clk, input signed [15:0] a, input [1:0] n, input [7:0] d, output logic [7:0] y, output [7:0] z);
  logic [7:0] m [0:7]; logic signed [3:0] idx [0:3]; always_comb for (int i = 0; i < 4; i++) idx[i] = a[4*i +: 4];
  always_ff @(posedge clk) begin if (idx[n] >= 0) m[idx[n]] <= d; y[$signed(a[n -: 1])] <= d[0]; for (int i = 0; i < 4; i++) y[$signed({1'b0, a[4*i +: 3]})] <= d[i]; end assign z = m[a[2:0]];
endmodule
