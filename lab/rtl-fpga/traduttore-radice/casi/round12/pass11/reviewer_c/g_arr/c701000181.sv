module c701000181 #(parameter R=5, C=9)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = d; acc = x;
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if (1'b1) m[(i+j)%R][j] = m[i][(j+1)%C] ^ m[j%R][i%C]; else m[a%R][j] = en[i]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  assign o[3*C +: C] = m[3];
  assign o[4*C +: C] = m[4];
  always_ff @(posedge clk) t <= m[a%R] ^ m[2];
endmodule
