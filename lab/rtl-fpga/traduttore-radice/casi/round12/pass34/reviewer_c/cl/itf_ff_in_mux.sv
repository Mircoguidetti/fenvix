interface ii; logic [7:0] x; endinterface
module t(input clk, input [1:0] a, input [3:0] d, output [3:0] q, output y);
logic r=0; logic [3:0] k=0; always_ff @(posedge clk) k <= k + d;
ii n();
always_ff @(posedge clk) r <= !r; always_comb n.x[0] = r & a[0];
assign n.x[7:4] = n.x[0] ? d : n.x[7:4];
assign q = n.x[7:4]; assign y = n.x[0];
endmodule
