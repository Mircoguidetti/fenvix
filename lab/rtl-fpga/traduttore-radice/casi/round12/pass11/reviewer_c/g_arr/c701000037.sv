module c701000037 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = ~x; acc = x;
    for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin m[i][C-1-j] = en[i] ^ en[i]; end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[R-1-i][j] = x[(j+3)%C] ^ ~x[j]; end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if ((a == i)) m[i][(j+i)%C] = en[i] ^ x[j]; else m[i][C-1-j] = x[j]; end
    m[0] = acc;
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[2];
endmodule
