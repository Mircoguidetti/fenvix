//C clk=6@1,en=4@1
module case_415100456(input clk, input en, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] l1 = 1; always_latch if (f) l1[3:0] = b + b;
logic [7:0] t2 [2]; always_ff @(negedge clk) if (clk) t2[f] <= l1;
wire [7:0] v3 = b ^ {8{(b[1] & en)}};
logic [7:0] t4 [2]; always_ff @(negedge clk) if (l1[5]) t4[1] <= t2[1] ^ {8{f}};
logic [7:0] q5 = '1; always_ff @(negedge clk iff t2[1][4]) begin if (f) q5 <= (b[1] ? t2[0] : t2[1]); else q5[2] <= ^t4[0]; end
logic [7:0] l6 = 0; always_latch if (q5[5]) l6[3:0] = (^b ? q5 : l1);
always_ff @(posedge clk) y0 <= (!a[0] ? t2[0] : l6);
always_comb y1 = a + t4[1];
assign y2 = (a[6] ? v3 : t2[1]) ^ l6;
endmodule
