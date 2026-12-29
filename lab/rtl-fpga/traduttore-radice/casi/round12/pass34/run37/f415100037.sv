//C clk=4@1,en=4@1,ck=4@1
module case_415100037(input clk, input en, input ck, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] q1; always_ff @(edge ck iff b[0]) begin if ((b[1] ^ clk)) q1 <= a ^ {8{(a[0] & en)}}; else q1[3] <= (en ^ f); end
logic l2; always_latch if (b[4]) l2 = !clk;
logic [7:0] q3 = '1; always_ff @(negedge clk) begin q3 <= q1; end
logic d4; always_ff @(negedge ck) d4 = (a[0] ^ ck);
wire w5 = !l2;
logic [7:0] l6 = 0; always_latch if (f) l6[3:0] = (q1[1] ? q3 : a);
always_ff @(posedge en) y0 <= b;
always_ff @(negedge clk iff (clk & f)) y1 <= y1 + l6 ^ {8{^l6}};
assign y2 = {a[6:0], !b[1]} ^ l6;
endmodule
