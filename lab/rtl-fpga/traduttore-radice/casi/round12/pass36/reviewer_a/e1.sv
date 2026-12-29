module e1(input logic clk, en, input logic [31:0] a, b, input logic [7:0] d1, d2, output logic [7:0] q, output logic [7:0] r);
 logic [7:0] l; always_latch if (en) l = a == b ? d1 : d2; assign q = en ? 8'd0 : l;
 always_ff @(posedge clk) r <= d1; endmodule
