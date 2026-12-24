module w2(input clk, input [7:0] d, input [2:0] i,j, input a,b, output reg [7:0] c, output reg [7:0] e);
  reg [7:0] m [0:7];
  always @(posedge clk) begin if (a) m[i] <= d; if (b) m[j] <= ~d; end
  always @(posedge clk) c <= m[i];
  always @* e = m[j];
endmodule
