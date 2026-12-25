module c701000189 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_comb begin
    for (int i=0;i<R;i++) m[i] = ~x; acc = x;
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if (d[j]) m[R-1-i][j] = ^m[i] ^ m[j%R][i%C]; end
    if (en[1]) for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin m[a%R][j] = m[j%R][i%C] ^ m[a%R][j]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
