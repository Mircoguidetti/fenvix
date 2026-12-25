module c701000132 #(parameter R=2, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = '0; acc = x;
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if ((b > j)) m[a%R][j] = d[j] ^ x[(j+i)%C] ^ m[a%R][j]; if ((d[j] ^ en[i]) & (a == i)) continue; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
