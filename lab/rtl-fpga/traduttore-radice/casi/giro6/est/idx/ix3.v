// intervalli che non partono da zero e salgono
module ix3(input clk, input [33:8] v, input [0:25] w, input [5:0] i6, input [3:0] i4, input [15:0] x16,
  output reg a, output reg b, output reg [3:0] c, output reg [3:0] d, output reg [3:0] e, output reg f);
  wire [0:15] z = x16;
  always @(posedge clk) begin
    a <= v[i6];
    b <= w[i6];
    c <= v[i4 +: 4];
    d <= w[i6 +: 4];
    e <= w[i4 -: 4];
    f <= z[i6];
  end
endmodule
