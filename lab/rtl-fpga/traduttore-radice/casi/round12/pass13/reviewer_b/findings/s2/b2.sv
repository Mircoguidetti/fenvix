module b2s(input clk, input [3:0] a, input en, output logic [3:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module b2(input clk, input [3:0] a, output [3:0] q, r); b2s u(.clk(clk), .a(a), .en(), .q(q)); b2s v(.clk(clk), .a(a), .q(r)); endmodule
