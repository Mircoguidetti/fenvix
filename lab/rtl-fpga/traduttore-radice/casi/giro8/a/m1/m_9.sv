module m_9(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [7:0] m [4:0];
  always @(posedge clk) begin case (s) 0: m[2] <= ~a; 1: m[$signed(x)] <= {b, a}; default: ; endcase q0 <= m[y - 2]; if (s[1]) q1 <= m[y]; end
  assign o = m[q0[3:0]];
endmodule
