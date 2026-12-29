//C clk=4@0,en=2@0
module case_415100912(input clk, input en, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [5];
wire w1 = !clk;
wire w2 = (f & b[1]);
logic l3 = 0; always_latch if ((clk ^ a[0])) l3 = ^b;
logic d4; always_ff @(negedge en) d4 <= ~d4;
logic [7:0] l5; always_latch if (en) l5[3:0] = m[a[2:0]];
wire [7:0] v6 = b ^ {8{!a[0]}};
logic [7:0] q7; always_ff @(posedge clk) begin if ((clk & f)) q7 <= (^b ? b : b); else q7[2] <= ^b; end
always_ff @(posedge clk) y0 <= q7 ^ {8{^v6}};
always_comb y1 = (^l5 ? b : b);
assign y2 = l5 + v6 ^ q7;
endmodule
