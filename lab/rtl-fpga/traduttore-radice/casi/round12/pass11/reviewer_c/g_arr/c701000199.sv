module c701000199 #(parameter R=3, C=5)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[i][j] = en[i] ^ m[i][(j+1)%C]; end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[(i+j)%R][j] = ~x[j] ^ x[(i+j)%C]; acc = acc ^ C'(m[i]); end
    m[a%R] = d;
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin m[(i+j)%R][j] = m[i][j] ^ m[j%R][i%C]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
