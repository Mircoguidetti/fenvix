module q(input clk, input rst, input we, input [3:0] x, output [3:0] o);
  reg [3:0] h;
  always @(posedge clk or posedge rst) if (rst) h[1:0] <= 2'd1; else if (we) h[1:0] <= x[1:0];
  always @(posedge clk or posedge rst) if (rst) h[3:2] <= 2'd2; else if (we) h[3:2] <= x[3:2];
  assign o = h;
endmodule
