module r5(input logic clk, we, input logic [31:0] base, off, tag, input logic [7:0] d, output logic [7:0] q);
 // one word of a buffer made of latches, written in the high half of the clock when base + off is its own tag
 logic [7:0] l; logic en; always_latch if (!clk) en = we && base + off == tag; wire g = clk & en; always_ff @(posedge g) l <= d; assign q = l; endmodule
