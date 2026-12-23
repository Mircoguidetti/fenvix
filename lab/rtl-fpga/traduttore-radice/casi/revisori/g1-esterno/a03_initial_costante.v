module q(input clk, input we, output [3:0] o);
  reg [3:0] h; initial h = 4'd6;
  always @(posedge clk) if (we) h <= 4'd6;
  assign o = h;
endmodule
