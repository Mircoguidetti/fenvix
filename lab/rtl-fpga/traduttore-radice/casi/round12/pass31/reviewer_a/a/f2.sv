module t(input clk, input [3:0] a, input [2:0] b, input [7:0] d, output logic [10:1] y, output logic [20:3] z, output logic [7:0] w);
  logic [7:0] m [5:1];
  always_ff @(posedge clk) begin y[a - 1] <= d[0]; y[a + 4'd1] <= d[3]; z[a + 3] <= d[1]; z[b * 2 + 3] <= d[2]; m[b] <= d; end
  assign w = m[b];
endmodule
