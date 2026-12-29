interface ii; logic [7:0] x; endinterface
module t(input clk, input [1:0] a, input [3:0] d, output [3:0] q, output y);
logic r=0; logic [3:0] k=0; always_ff @(posedge clk) k <= k + d;
ii n();
always_ff @(posedge clk) r <= !r ^ a[1]; assign n.x[0] = r;
always @* if (n.x[0]) n.x[7:4] = d ^ {3'b0,n.x[0]};
assign q = n.x[7:4]; assign y = n.x[0];
endmodule
