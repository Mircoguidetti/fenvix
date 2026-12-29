//C clk=4@0,en=2@0,ck=6@2
module case_415100040(input clk, input en, input ck, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [8];
wire w1 = clk;
logic [7:0] l2; always_latch if (f) l2[3:0] = a;
logic l3; always_latch if (a[0]) l3 = f;
always_ff @(posedge en) y0 <= (a[2] ? b : a);
always_comb y1 = {l2[6:0], a[6]};
assign y2 = (!w1 ? b : b) ^ l2;
endmodule
