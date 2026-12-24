// two clocks; on the second one there is only a check that prints (simulation message), as in many real modules
module clk_unused(input clk, input clk2, input [7:0] d, input err, output reg [7:0] q);
  always @(posedge clk) q <= q + d;
  always @(posedge clk2) if (err) $display("error at %d", d);
endmodule
