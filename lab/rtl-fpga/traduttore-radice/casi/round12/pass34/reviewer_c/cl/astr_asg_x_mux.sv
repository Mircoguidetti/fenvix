interface ii; logic [7:0] x; endinterface
module t(input clk, input [1:0] a, input [3:0] d, output [3:0] q, output y);
logic r=0; logic [3:0] k=0; always_ff @(posedge clk) k <= k + d;
struct packed {logic [3:0] l; logic e;} x [2];
always_ff @(posedge clk) r <= !r ^ a[1]; assign x[0].e = r;
assign x[1].l = x[0].e ? d ^ {3'b0,x[0].e} : x[1].l;
assign q = x[1].l; assign y = x[0].e;
endmodule
