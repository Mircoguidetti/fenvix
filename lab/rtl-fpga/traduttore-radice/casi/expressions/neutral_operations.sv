module neutral_operations(input clk, input [2:0] a, input signed [3:0] b, input [31:0] d, output reg [7:0] o, output reg [3:0] p, output reg q, output reg r, output reg t);
  reg [7:0] m [0:9]; reg [11:2] v; reg [0:5] w;
  always @(posedge clk) begin
    m[(d[3:0] % 10) >> 0] <= d[15:8]; v[(b >> 0) + 3] <= d[16]; w[(a * 1) - 1] <= d[17];
    o <= m[(b / 1) + 0]; p <= {v[(b >>> 0) - 1], v[(a | 0) + 4], w[(b - 0) * 1], w[((a ^ 0) << 0) + 1]};
    q <= v[(b + 0) >>> 1]; r <= m[((d[21:18] >> 0) + b) >> 0][(a + 0) - 1]; t <= w[(b / 1) - 1 >> 0];
  end
endmodule
