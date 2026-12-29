//C clk=2@0
module case_415100491(input clk, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [8];
logic l1 = 0; always_latch if (!clk) l1 = f;
logic [7:0] q2; always_ff @(negedge b[1]) begin if (f) q2 <= a + b; end
logic [7:0] q3 = 0; always_ff @(negedge clk) begin q3 <= b + b; end
logic [7:0] l4 = 0; always_latch if (^q3) l4[3:0] = a;
always_ff @(posedge clk) y0 <= a;
always_ff @(negedge clk iff (f | l1)) y1 <= y1 + b ^ {8{!f}};
assign y2 = {q3[6:0], (l1 ^ b[1])} ^ l4;
endmodule
