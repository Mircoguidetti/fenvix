module cnt(input clk, input logic [3:0] start = 4'd9, output logic [3:0] q);
 logic [3:0] r = start; always_ff @(posedge clk) r <= r + 1; assign q = r;
endmodule
module c6(input clk, output [3:0] a); cnt u0(.clk, .start(4'd2), .q(a)); endmodule
