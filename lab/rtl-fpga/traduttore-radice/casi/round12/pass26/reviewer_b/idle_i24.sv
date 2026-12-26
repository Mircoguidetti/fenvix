//C clk=6@1,en=4@0
module i24(input clk, en, f, input [7:0] a, output logic [7:0] q, output [7:0] y);
logic l; always_latch if (en) l = f; always_ff @(posedge l) q <= q + 1; logic [7:0] r; always_ff @(posedge clk) r <= q; logic one = 1; always_ff @(posedge en) one <= one | f; assign y = r; 
endmodule
