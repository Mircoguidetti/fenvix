module c701000142 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_comb begin
    for (int i=0;i<R;i++) m[i] = x; acc = x;
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin m[R-1-i][j] = m[(i+1)%R][j] ^ m[i][(j+1)%C]; if (en[i] & (d[j] ^ en[i])) break; end
    m[0] = d;
    if (en[0]) for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if (1'b1) m[(i+j)%R][j] = en[i] ^ x[(j+3)%C]; else m[i][(j+i)%C] = d[j] ^ x[(j+i)%C]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
