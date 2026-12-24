// an array as output
module t(input clk, input [7:0] a, output logic [7:0] y);
  typedef logic [7:0] m_t [0:3];
  task automatic f(input logic [1:0] n, input logic [7:0] x, output m_t p);
    m_t q;
    for (int i = 0; i < 4; i++) p[i] = x + 8'(n) + 8'(i);
    if (n != 0) begin f(n - 2'd1, x ^ 8'h5a, q); for (int i = 0; i < 4; i++) p[i] = p[i] + (q[3-i] ^ 8'h33); end
  endtask
  always_ff @(posedge clk) begin m_t w; f(3, a, w); y <= w[0] ^ w[1] ^ (w[2] + w[3]); end
endmodule
