//C clk=4@1,en=6@2
module case_415100981(input clk, input en, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
function automatic logic g(input logic [7:0] x); if (en) return x[1]; return ^x; endfunction
logic [7:0] q1 = 0; always_ff @(posedge en) begin q1 <= {b[6:0], (a[0] & en)}; end
logic [7:0] l2; always_latch if (en) l2[3:0] = {a[6:0], !a[0]};
logic [7:0] t3 [2]; always_ff @(negedge clk) if (g(a)) t3[1] <= b ^ {8{f}};
always_ff @(posedge clk) y0 <= l2 ^ {8{b[2]}};
always_comb y1 = {l2[6:0], (en ^ en)};
assign y2 = t3[1] + l2 ^ t3[1];
endmodule
