//C clk=4@1
module case_415100280(input clk, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] q1 = '1; always_ff @(posedge clk iff !f or negedge rst) begin if (!rst) q1 <= 0; else begin if (^b) q1 <= (^a ? b : b); end end
logic [7:0] l2 = '1; always_latch if (f) l2 = a;
logic [7:0] l3; always_latch if (a[0]) l3[3:0] = q1 ^ {8{(b[1] & b[1])}};
always_ff @(posedge clk) y0 <= q1;
always_comb y1 = l3;
assign y2 = (b[0] ? l2 : q1) ^ l3;
endmodule
