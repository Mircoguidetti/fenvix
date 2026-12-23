// vettori di lunghezza 1, 2, 3 e larghi
module ix4(input clk, input v1, input [1:0] v2, input [2:0] v3, input [99:0] v100, input [6:0] i7, input [1:0] i2,
  output reg a, output reg b, output reg c, output reg [3:0] d);
  wire [0:0] k = v1;
  always @(posedge clk) begin
    a <= k[i2];
    b <= v2[i7];
    c <= v3[i7];
    d <= v100[i7[5:0] +: 4];
  end
endmodule
