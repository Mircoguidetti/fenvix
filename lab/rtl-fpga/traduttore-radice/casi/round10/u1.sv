module u1(input clk, input clk2, input en, input [5:0] d, output reg [5:0] q, output reg [5:0] r);
  always @(posedge clk) r <= d;
  always_ff @(posedge clk2 iff (en & ~en)) q <= d;
endmodule
