module c701000118 #(parameter R=4, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = (i == 1) ? d : x; acc = x;
    if (en[0]) for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[i][j] = x[j] ^ m[i][j]; acc = acc + C'(m[(i+1)%R]); end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (x[j]) m[a%R][j] = m[i][(j+1)%C] ^ ~x[j]; end
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if ((b > j)) m[i][(j+i)%C] = d[j] ^ x[(j+i)%C] ^ d[j]; else m[i][C-1-j] = en[i]; if ((a == i) & x[j]) break; acc = acc | C'(m[i]); end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  assign o[3*C +: C] = m[3];
  always_ff @(posedge clk) t <= m[a%R] ^ m[2];
endmodule
