module c701000007 #(parameter R=3, C=5)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = x; acc = x;
    m[1] = acc;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[i][(j+i)%C] = ~x[j] ^ ^m[i]; end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[R-1-i][j] = ^x ^ m[i][j]; if (en[i] & (b > j)) break; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[2];
endmodule
