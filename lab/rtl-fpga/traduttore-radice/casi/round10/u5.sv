module u5(input clk, input clk2, input [1:0] m, input [5:0] d, output reg [5:0] q, output reg [5:0] r);
  // la condizione non puo' mai valere: m non e' insieme 1 e 2
  always @(posedge clk) r <= d;
  wire a = m == 1, b = m == 2;
  always_ff @(posedge clk2 iff (a & b)) q <= d;
endmodule
