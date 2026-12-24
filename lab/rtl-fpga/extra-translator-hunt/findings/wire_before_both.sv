// The common form of wire_before_blocking.sv: both lines use `=`, and the block sits in a module inside another one.
// At a clock edge y takes next (x + 1, x not yet changed), then x grows by step: y must be the old x + 1.
module inner_block(input clk, input [7:0] step, output logic [7:0] y);
  logic [7:0] x = 0;
  wire [7:0] next = x + 1;
  always @(posedge clk) begin
    y = next;
    x = x + step;
  end
endmodule

module wire_before_both(input clk, input [7:0] step, output [7:0] q);
  wire [7:0] y;
  inner_block b(.clk(clk), .step(step), .y(y));
  assign q = ~y;
endmodule
