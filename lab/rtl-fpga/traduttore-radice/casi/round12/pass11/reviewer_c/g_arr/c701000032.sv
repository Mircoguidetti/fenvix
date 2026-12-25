module c701000032 #(parameter R=4, C=4)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[R-1-i][j] = x[(i+j)%C] ^ x[j]; end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (d[j] & en[i]) m[a%R][j] = x[j] ^ m[i][j]; acc = acc | C'(m[i]); end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[i][C-1-j] = x[j] ^ ~x[j]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  assign o[3*C +: C] = m[3];
  always_ff @(posedge clk) t <= m[a%R] ^ m[2];
endmodule
