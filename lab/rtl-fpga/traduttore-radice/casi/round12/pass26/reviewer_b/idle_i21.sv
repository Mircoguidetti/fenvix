//C clk=6@1,en=4@0
module i21(input clk, en, f, input [7:0] a, output logic [7:0] q, output [7:0] y);
logic [7:0] l; always_latch if (en & f) l = l0; logic [7:0] l0; always_latch if (!en) l0 = a; always_ff @(posedge clk) q <= l; logic z = 0; always_ff @(negedge en) if (f) z <= z; 
endmodule
