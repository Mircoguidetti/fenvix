module c701000121 #(parameter R=3, C=5)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = d; acc = x;
    if (en[1]) for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin if (en[i]) m[i][j] = ~x[j] ^ x[(j+3)%C]; else m[i][C-1-j] = d[j]; end
    if (en[0]) for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin if ((b > j)) m[i][j] = d[j] ^ x[(j+i)%C] ^ ^m[i]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
