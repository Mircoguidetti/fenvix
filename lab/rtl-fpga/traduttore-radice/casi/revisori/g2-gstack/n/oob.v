module q(input clk, input [2:0] a, input [3:0] d, input we, output [3:0] o);
  reg [3:0] m [0:5]; reg [3:0] r = 0;
  always @(posedge clk) begin if (we && a < 6) m[a] <= d; r <= m[a]; end
  assign o = r;
endmodule
