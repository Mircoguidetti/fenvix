//C clk=4@1,en=4@1,ck=2@0
module case_415100282(input clk, input en, input ck, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
function automatic logic g(input logic [7:0] x); if (clk) return x[7]; return ^x; endfunction
logic [7:0] q1; always_ff @(posedge ck) begin if ((en ^ ck)) q1 <= ((f ^ en) ? b : a); end
logic [7:0] l2; always_latch if (g(a)) l2[3:0] = {b[6:0], g(q1)};
logic [7:0] t3 [2]; always_ff @(posedge ck) if ((clk | a[0])) t3[1] <= {a[6:0], ck};
wire w4 = ^l2;
logic [7:0] q5; always_ff @(posedge en iff g(t3[0])) begin q5 <= b; end
logic [7:0] q6; always_ff @(posedge clk) begin if (q1[4]) q6 <= t3[1] ^ {8{!clk}}; end
always_ff @(posedge ck) y0 <= t3[1] ^ {8{g(q1)}};
always_ff @(negedge clk iff g(t3[0])) y1 <= y1 + t3[1] ^ {8{!w4}};
assign y2 = l2 ^ {8{f}} ^ q6;
endmodule
