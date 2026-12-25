module c701000192 #(parameter R=5, C=9)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = x; acc = x;
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if (x[j]) m[R-1-i][j] = m[i][(j+1)%C] ^ x[j]; if (d[j] & en[i] & (b > j)) break; acc = acc | C'(m[a%R]); end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[i][j] = x[(i+j)%C] ^ ^m[i]; end
    if (en[1]) for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin m[a%R][j] = x[j] ^ ~x[j]; acc = acc | C'(m[(i+1)%R]); end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  assign o[3*C +: C] = m[3];
  assign o[4*C +: C] = m[4];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
