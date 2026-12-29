//C clk=6@1,en=2@0
module case_415100945(input clk, input en, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [5];
logic [7:0] t1 [2]; always_ff @(posedge clk) if (!en) t1[0] <= {b[6:0], !a[0]};
logic [7:0] l2; always_latch if (!a[0]) l2[3:0] = b ^ {8{f}};
logic [7:0] t3 [2]; always_ff @(negedge clk) if (^t1[0]) t3[0] <= (f ? b : a);
logic [7:0] q4 = '1; always_ff @(negedge clk) begin begin if (^t3[1]) q4 <= b + t1[1]; else q4[2] <= clk; if (t3[0][5]) m[t3[0][2:0]] <= m[b[2:0]]; end end
logic [7:0] q5; always_ff @(negedge clk) begin if (^t1[0]) q5 <= a + t3[1]; end
logic [7:0] q6 = '1; always_ff @(posedge en) begin if ((a[0] | en)) q6 <= q4; else q6[2] <= en; end
logic [7:0] q7 = 0; always_ff @(posedge a[0] iff (en ^ a[0])) begin q7 <= {b[6:0], ^b}; end
always_ff @(posedge en) y0 <= a;
always_ff @(negedge clk iff (clk ^ f)) y1 <= y1 + m[q7[2:0]];
assign y2 = l2 ^ q7;
endmodule
