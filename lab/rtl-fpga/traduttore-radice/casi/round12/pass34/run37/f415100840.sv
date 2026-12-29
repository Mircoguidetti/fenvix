//C clk=2@0
module case_415100840(input clk, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [5];
function automatic logic g(input logic [7:0] x); if (f) return x[5]; return x[0]; endfunction
logic [7:0] l1 = '1; always_latch if (g(b)) l1[3:0] = b + a;
logic [7:0] q2 = 1; always_ff @(edge a[0]) begin begin if (a[0]) q2 <= (g(b) ? l1 : b); if (g(a)) m[a[2:0]] <= b ^ {8{!clk}}; end end
logic [7:0] q3; always_ff @(negedge clk) begin q3 <= {l1[6:0], (b[1] & clk)}; end
logic [7:0] q4; always_ff @(negedge clk) begin q4 <= q3 + a; end
logic [7:0] t5 [2]; always_ff @(negedge clk) if (^b) t5[1] <= {q2[6:0], b[7]};
wire w6 = g(t5[1]);
wire [7:0] v7 = q4;
always_ff @(posedge clk) y0 <= (g(b) ? b : l1);
always_ff @(negedge clk iff ^b) y1 <= y1 + ((f ^ a[0]) ? t5[0] : q2);
assign y2 = q3 ^ v7;
endmodule
