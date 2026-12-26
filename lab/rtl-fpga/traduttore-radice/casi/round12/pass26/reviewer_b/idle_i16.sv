//C clk=2@0,en=8@3
module i16(input clk, en, f, input [7:0] a, output logic [7:0] q, output [7:0] y);
logic l; always_latch if (en) l = f; always_ff @(posedge clk or posedge l) if (l) q <= 0; else q <= q + 1; always @(posedge en) assert (a != 3); 
endmodule
