module q(input clk, input rst, input we, input [1:0] a, input [1:0] ra, input [7:0] d, output [7:0] o);
  reg [7:0] m [0:3]; integer i;
  always @(posedge clk) if (rst) begin for (i=0;i<4;i=i+1) m[i] <= i+3; end else if (we) m[a] <= d;
  assign o = m[ra];
endmodule
