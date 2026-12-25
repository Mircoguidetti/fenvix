module c701000036 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = '0; acc = x;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if ((a == i)) m[i][j] = x[j] ^ ~x[j]; if (x[j] & d[j]) break; acc = acc ^ C'(m[(i+1)%R]); end
    if (x[0]) for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin m[R-1-i][j] = m[i][j] ^ m[i][(j+1)%C]; end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if ((d[j] ^ en[i])) m[(i+j)%R][j] = x[(i+j)%C] ^ x[j]; else m[(i+j)%R][j] = d[j] ^ x[(j+i)%C]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
