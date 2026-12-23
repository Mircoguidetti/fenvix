module q(input clk, input rst_n, input [3:0] a, output reg [3:0] o, output reg [3:0] p, output reg [3:0] s);
  wire nc = ~clk; wire c2 = ~nc;
  always @(posedge c2) o <= a;
  always @(negedge nc) p <= a;
  always @(negedge c2) s <= a;
endmodule
