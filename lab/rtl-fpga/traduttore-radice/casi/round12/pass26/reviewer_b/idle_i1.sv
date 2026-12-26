//C clk=8@0,en=2@0
module i1(input clk, en, f, input [7:0] a, output logic [7:0] q, output [7:0] y);
logic l; always_latch if (en) l = f; always_ff @(posedge clk) q <= {q[6:0], l}; always @(posedge en) if (f) $display("x"); 
endmodule
