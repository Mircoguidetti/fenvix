//C clk=2@0,en=2@0
module case_415100075(input clk, input en, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [5];
function automatic logic g(input logic [7:0] x); if (clk) return x[2]; return ^x; endfunction
logic [7:0] t1 [2]; always_ff @(posedge clk) if (g(b)) t1[b[1]] <= m[a[2:0]];
logic [7:0] l2 = 0; always_latch if (^t1[1]) l2[3:0] = {t1[0][6:0], (a[0] & a[0])};
logic [7:0] q3; always_ff @(negedge en iff (en | en)) begin begin if ((f ^ clk)) q3 <= l2 ^ {8{(f | a[0])}}; else q3[3] <= !b[1]; if (en) m[b[2:0]][3:0] <= a ^ {8{g(a)}}; end end
wire w4 = clk;
always_ff @(posedge clk) y0 <= l2 ^ {8{f}};
always_ff @(negedge en iff t1[1][4]) y1 <= y1 + {b[6:0], g(l2)};
assign y2 = q3 ^ q3;
endmodule
