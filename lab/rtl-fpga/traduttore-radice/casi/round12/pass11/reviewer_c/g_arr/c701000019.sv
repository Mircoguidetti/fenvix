module c701000019 #(parameter R=4, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if ((d[j] ^ en[i])) m[i][C-1-j] = m[a%R][j] ^ m[(i+1)%R][j]; else m[i][j] = ^x; acc = acc + C'(m[i]); end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[(i+j)%R][j] = d[j] ^ en[i]; if (1'b1 & (b > j)) break; acc = acc + C'(m[(i+1)%R]); end
    for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin if (1'b1) m[i][(j+i)%C] = ^m[i] ^ d[j]; if (d[j] & d[j]) break; acc = acc + C'(m[a%R]); end
    m[0] = acc;
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  assign o[3*C +: C] = m[3];
  always_ff @(posedge clk) t <= m[a%R] ^ m[3];
endmodule
