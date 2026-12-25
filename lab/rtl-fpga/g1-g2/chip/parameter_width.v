// round 33 (HIGH, five reviewers): parameters without a type and with an expression as default take the width and the
// sign of the value given: the same number in 8 bits is another logic here (d + OFFSET is unsigned as soon as OFFSET is)
module pwd #(parameter OFFSET = -3, parameter MASK = ~8'h0F, parameter TWICE = OFFSET * 2)
            (input clk, input [15:0] d, output reg [15:0] q);
  initial q = 16'd0;
  always @(posedge clk) q <= (d + OFFSET) ^ {MASK, 1'b1} ^ TWICE;
endmodule
