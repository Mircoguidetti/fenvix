//C clk=6@1,en=4@0
module i20(input clk, en, f, input [7:0] a, output logic [7:0] q, output [7:0] y);
logic l; always_latch if (!en) l = f; wire g = clk & l; always_ff @(posedge g) q <= q + a; logic one = 1; always_ff @(posedge en) one <= 1; 
endmodule
