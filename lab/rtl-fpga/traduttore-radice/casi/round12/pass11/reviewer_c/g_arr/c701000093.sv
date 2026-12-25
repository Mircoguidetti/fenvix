module c701000093 #(parameter R=4, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = ~x; acc = x;
    for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin if (en[i]) m[i][(j+i)%C] = d[j] ^ x[(j+i)%C] ^ m[i][j]; if (d[j] & d[j] & en[i]) continue; end
    m[1] = d;
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin m[a%R][j] = ~x[j] ^ x[(j+3)%C]; acc = acc | C'(m[(i+1)%R]); end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  assign o[3*C +: C] = m[3];
  always_ff @(posedge clk) t <= m[a%R] ^ m[2];
endmodule
