module c701000136 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_comb begin
    for (int i=0;i<R;i++) m[i] = (i == 1) ? d : x; acc = x;
    for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin if ((d[j] ^ en[i])) m[a%R][j] = x[(j+3)%C] ^ d[j] ^ x[(j+i)%C]; if ((d[j] ^ en[i]) & 1'b1) continue; end
    for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin m[(i+j)%R][j] = en[i] ^ d[j]; acc = acc ^ C'(m[(i+1)%R]); end
    m[1] = x ^ acc;
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
