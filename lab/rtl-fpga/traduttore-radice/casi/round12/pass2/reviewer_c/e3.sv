module e3(input clk, input e, input [7:0] a, input [1:0] c, output [7:0] y, output [7:0] w);
  reg [7:0] m [0:3];
  always @(posedge clk) begin m[c][3:0] = a[3:0]; if (e) m[c][7:4] = m[c][3:0]; end
  always @(posedge clk) if (!e) m[c][7:4] = a[7:4];
  assign y = m[c]; assign w = m[0]^m[3];
endmodule
