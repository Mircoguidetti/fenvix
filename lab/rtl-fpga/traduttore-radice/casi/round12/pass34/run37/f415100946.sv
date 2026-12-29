//C clk=4@1
module case_415100946(input clk, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [4];
function automatic logic g(input logic [7:0] x); if (f) return x[3]; return 1; endfunction
logic [7:0] q1; always_ff @(posedge clk iff ^b) begin if (^a) q1 <= ((a[0] | a[0]) ? a : b); else q1[1] <= f; end
logic l2; always_latch if (clk) l2 = (a[0] ^ f);
logic [7:0] l3 = 1; always_latch if ((l2 | clk)) l3[3:0] = a ^ {8{g(b)}};
wire [7:0] v4 = m[l3[2:0]];
wire [7:0] v5 = (!l2 ? b : b);
logic [7:0] q6 = 1; always_ff @(negedge clk) begin q6 <= a; end
logic [7:0] q7 = 0; always_ff @(posedge clk) begin begin q7 <= q6 ^ {8{(l2 | a[0])}}; if (g(b)) m[q1[2:0]] <= v5 + v4; end end
always_ff @(posedge clk) y0 <= m[q1[2:0]];
always_comb y1 = q1 ^ {8{^b}};
assign y2 = q7 + v4 ^ q7;
endmodule
