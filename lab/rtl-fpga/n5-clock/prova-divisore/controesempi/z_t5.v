module q(
  input clk,
  input c,
  output reg [3:0] o0, // uscita registrata; vale 4 dopo c
  output reg [3:0] o1
);
  always @(posedge clk) o1 <= o1 + 4'd1;
  always @(posedge clk) if (c) o0 <= 4'd4;
endmodule
