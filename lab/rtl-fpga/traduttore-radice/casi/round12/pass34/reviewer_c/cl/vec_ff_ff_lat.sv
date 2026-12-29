interface ii; logic [7:0] x; endinterface
module t(input clk, input [1:0] a, input [3:0] d, output [3:0] q, output y);
logic r=0; logic [3:0] k=0; always_ff @(posedge clk) k <= k + d;
logic [7:0] x;
always_ff @(posedge clk) r <= !r; always_comb x[0] = r & a[0];
always_latch if (x[0]) x[7:4] = k;
assign q = x[7:4]; assign y = x[0];
endmodule
