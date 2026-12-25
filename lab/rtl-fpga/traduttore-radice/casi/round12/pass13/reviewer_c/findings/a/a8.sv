module sub(input clk, input [3:0] d, input en, output logic [3:0] q); always_ff @(posedge clk) if (en) q <= d; endmodule
module a8(input clk, input [3:0] a, output [3:0] q, output [3:0] q2);
  wire [3:0] n; supply0 g; supply1 v;
  sub u(.clk(clk), .d(a), .en(1'b1), .q(q)); sub w(.clk, .d({a[3:1],1'b0}), .en(v), .q(n)); assign q2 = n | {4{g}};
endmodule
