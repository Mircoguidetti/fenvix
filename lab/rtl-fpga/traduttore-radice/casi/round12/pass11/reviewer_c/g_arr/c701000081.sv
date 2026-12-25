module c701000081 #(parameter R=2, C=33)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = d; acc = x;
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin m[i][(j+i)%C] = ~x[j] ^ en[i]; end
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin m[i][(j+i)%C] = ^x ^ x[(j+3)%C]; if (d[j] & en[(i+j)%R]) continue; end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if (x[j]) m[i][C-1-j] = x[j] ^ ^m[i]; else m[(i+j)%R][j] = x[j]; acc = acc ^ C'(m[a%R]); end
    m[1] = d;
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
