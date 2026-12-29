interface ii; logic [7:0] x; endinterface
module t(input clk, input [1:0] a, input [3:0] d, output [3:0] q, output y);
logic r=0; logic [3:0] k=0; always_ff @(posedge clk) k <= k + d;
struct packed {logic [3:0] l; logic [2:0] f; logic e;} x;
always_ff @(posedge clk) r <= !r; always_comb x.e = r & a[0];
always_latch if (x.e) x.l = d;
assign q = x.l; assign y = x.e;
endmodule
