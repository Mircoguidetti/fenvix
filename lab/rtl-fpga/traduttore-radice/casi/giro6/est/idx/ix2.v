// indici variabili: larghezze e versi vari
module ix2(input clk, input [25:0] v, input [2:0] i3, input [3:0] i4, input [5:0] i6, input signed [3:0] s4,
  output reg [7:0] a, output reg [7:0] b, output reg [3:0] c, output reg [3:0] d, output reg [7:0] e, output reg f);
  always @(posedge clk) begin
    a <= v[i6 +: 8];
    b <= v[i6 -: 8];
    c <= v[i4 -: 4];
    d <= v[i3 -: 4];
    e <= v[s4 +: 8];
    f <= v[s4];
  end
endmodule
