//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module f8(input clk, input g, input [7:0] a, output [7:0] y, z);
 genvar i; logic [7:0] q [2]; generate for (i = 0; i < 2; i++) begin : G logic v; if (i == 0) assign v = g; else always_ff @(posedge clk) v <= a[i]; sub m(.clk, .en(v), .a, .q(q[i])); end endgenerate assign y = q[0], z = q[1];
endmodule
