module m_1034(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output [9:0] o);
  reg [8:0] m [0:1];
  always @(posedge clk) begin if (we && b[1]) begin m[y] <= a; m[0] <= m[q0[3:0]]; end q0 <= m[y[2:0]]; q1 <= {m[q0[3:0]], b}; end
  assign o = m[z];
endmodule
