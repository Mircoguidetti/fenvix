module q(input clk, input rst, input we, input [2:0] a, input [7:0] d, output [7:0] o0);
  reg [7:0] m [0:7]; integer i;
  always @(posedge clk) if (rst) begin for (i = 0; i < 8; i = i + 1) m[i] <= 8'd0; end else if (we) m[a] <= d;
  assign o0 = m[a];
endmodule
