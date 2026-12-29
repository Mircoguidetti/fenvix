//C clk=6@2,en=6@1
module case_415100875(input clk, input en, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] l1 = '1; always_latch if (b[7]) l1[3:0] = (f ? a : a);
logic d2; always_ff @(posedge en) d2 = (a[0] | a[0]);
logic [7:0] q3 = 0; always_ff @(posedge clk) begin if (d2) q3 <= l1; end
logic [7:0] q4 = 0; always_ff @(posedge clk iff f) begin q4 <= (q3[6] ? q3 : b); end
logic [7:0] t5 [2]; always_ff @(negedge en) if (!d2) t5[0] <= (f ? l1 : a);
logic [7:0] q6; always_ff @(posedge clk or posedge b[1]) begin if (b[1]) q6 <= 0; else begin q6 <= q3 ^ {8{(b[1] & a[0])}}; end end
always_ff @(posedge en) y0 <= l1 + t5[0];
always_ff @(negedge clk iff q4[6]) y1 <= y1 + {b[6:0], !d2};
assign y2 = (^b ? q3 : t5[1]) ^ q6;
endmodule
