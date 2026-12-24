// round 30: a chip with an inner signal (cnt) that a bench bind connects
module bd(input clk, input [7:0] d, output reg [7:0] q);
  reg [7:0] cnt = 8'h00;
  initial q = 8'h00;
  always @(posedge clk) begin cnt <= cnt + 8'd1; q <= q + d; end
endmodule
