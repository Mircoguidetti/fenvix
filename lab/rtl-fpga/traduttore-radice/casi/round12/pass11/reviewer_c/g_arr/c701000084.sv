module c701000084 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_comb begin
    for (int i=0;i<R;i++) m[i] = '0; acc = x;
    for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin m[i][(j+i)%C] = ~x[j] ^ ^x; end
    m[a%R] = d;
    if (en[1]) for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[(i+j)%R][j] = ^x ^ ~x[j]; acc = acc + C'(m[(i+1)%R]); end
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if (x[j]) m[R-1-i][j] = x[(i+j)%C] ^ m[a%R][j]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
