//C clk=4@0,en=4@1,ck=6@2
module case_415100630(input clk, input en, input ck, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [4];
logic [7:0] q1; always_ff @(posedge clk or negedge rst) begin if (!rst) q1 <= b; else begin if (!b[1]) q1 <= a + b; end end
logic [7:0] q2 = 0; always_ff @(negedge en) begin q2 <= b; end
logic d3; always_ff @(posedge en) d3 <= ~d3;
logic d4 = '1; always_ff @(posedge d3) d4 <= ^a;
logic [7:0] t5 [2]; always_ff @(posedge ck) if (!ck) t5[1] <= (!d3 ? q1 : q2);
logic [7:0] l6 = 0; always_latch if (q1[3]) l6[3:0] = m[a[2:0]];
always_ff @(posedge en) y0 <= t5[0] + l6;
always_comb y1 = ((d3 | en) ? t5[1] : l6);
assign y2 = q2 ^ {8{f}} ^ l6;
endmodule
