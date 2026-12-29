//C clk=2@0,en=4@1
module case_415100350(input clk, input en, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic l1; always_latch if (f) l1 = b[4];
logic [7:0] t2 [2]; always_ff @(negedge en) if (b[6]) t2[l1] <= a ^ {8{f}};
logic d3; always_ff @(negedge clk) d3 <= f;
logic [7:0] l4 = 1; always_latch if ((d3 & f)) l4[3:0] = t2[1] ^ {8{t2[0][3]}};
always_ff @(posedge en) y0 <= t2[1] + a;
always_comb y1 = {t2[0][6:0], b[6]};
assign y2 = t2[1] ^ {8{a[7]}} ^ l4;
endmodule
