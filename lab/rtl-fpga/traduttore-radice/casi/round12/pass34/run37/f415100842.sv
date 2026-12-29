//C clk=6@2,en=4@0,ck=2@0
module case_415100842(input clk, input en, input ck, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] q1; always_ff @(posedge clk) begin if (!clk) q1 <= b; end
wire w2 = en;
logic [7:0] l3; always_latch if ((b[1] & f)) l3[3:0] = (b[1] ? a : b);
logic [7:0] t4 [2]; always_ff @(posedge clk) if (!en) t4[1] <= {q1[6:0], en};
logic [7:0] q5 = '1; always_ff @(negedge en or negedge rst) begin if (!rst) q5 <= 5; else begin if (a[0]) q5 <= q1; else q5[1] <= (en ^ ck); end end
logic [7:0] t6 [2]; always_ff @(posedge clk) if (a[4]) t6[1] <= (!en ? l3 : q1);
always_ff @(posedge en) y0 <= t6[1] + q1;
always_ff @(negedge en iff !a[0]) y1 <= y1 + t6[1];
assign y2 = q5 ^ t6[1];
endmodule
