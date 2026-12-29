module r3(input logic clk, we, input logic [31:0] a, b, input logic [7:0] d, output logic [7:0] q);
 // one word of a buffer made of latches, written in the high half of the clock when the tag is the right one
 logic [7:0] l; logic en; always_latch if (!clk) en = we && a == b + 32'h0123_4567; wire g = clk & en; always_ff @(posedge g) l <= d; assign q = l; endmodule
