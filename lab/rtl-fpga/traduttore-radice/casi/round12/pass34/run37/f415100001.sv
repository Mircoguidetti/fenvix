//C clk=4@1
module case_415100001(input clk, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [5];
logic l1 = 1; always_latch if (!a[0]) l1 = f;
logic [7:0] q2; always_ff @(posedge clk) begin begin q2 <= ((clk | a[0]) ? a : a); if (^b) m[a[2:0]] <= (!a[0] ? a : b); end end
logic d3; always_ff @(negedge clk) d3 <= ~d3;
logic [7:0] t4 [2]; always_ff @(negedge clk) if (clk) t4[l1] <= b + q2;
logic [7:0] q5 = '1; always_ff @(negedge b[1] or posedge f) begin if (f) q5 <= 0; else begin if (l1) q5 <= b ^ {8{(clk | b[1])}}; end end
logic [7:0] l6; always_latch if (!clk) l6[3:0] = m[q5[2:0]];
always_ff @(posedge clk) y0 <= ((clk | clk) ? t4[0] : q5);
always_ff @(negedge clk iff (b[1] & d3)) y1 <= y1 + q2 + l6;
assign y2 = (clk ? q2 : q5) ^ l6;
endmodule
