module m_1028(input clk, input we, input [2:0] s, input [3:0] x, input [3:0] y, input signed [4:0] z, input [7:0] a, input signed [3:0] b, output reg [15:0] q0, output reg [11:0] q1, output signed [9:0] o);
  reg signed [3:0] m [6:-3];
  always @(posedge clk) begin if (we && b[1]) begin m[q0[3:0]] <= {b, a}; m[{1'b0, x[2:0]}] <= b; end m[q0[3:0]] <= ~a; m[4] <= ~a; end
  always @(posedge clk) begin q0 <= m[$signed(x)]; q1 <= m[x + 1] + a; end
  assign o = m[y - 2];
endmodule
