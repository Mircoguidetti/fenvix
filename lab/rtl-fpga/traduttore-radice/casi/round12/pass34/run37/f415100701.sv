//C clk=2@0
module case_415100701(input clk, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [5];
logic d1; always_ff @(negedge b[1]) d1 <= ~d1;
logic d2; always_ff @(posedge d1) d2 <= (clk | b[1]);
logic [7:0] l3; always_latch if (^b) l3[3:0] = m[a[2:0]];
wire [7:0] v4 = (l3[6] ? a : l3);
always_ff @(posedge clk) y0 <= v4 + l3;
always_comb y1 = b + b;
assign y2 = l3 ^ {8{b[7]}} ^ v4;
endmodule
