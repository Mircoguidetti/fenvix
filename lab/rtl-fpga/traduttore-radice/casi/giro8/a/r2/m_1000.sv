module m_1000(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [32:0] m [1:-3];
  always @(posedge clk) begin case (s) 0: m[q0[3:0]] <= q1; 1: m[y[2:0]] <= {b, a}; default: ; endcase if (we && b[1]) m[z][30:28] <= m[x]; q0 <= m[y]; q1 <= {m[x + 1], b}; end
  assign o = m[x ^ y];
endmodule
