module o3(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
typedef union packed {logic [7:0] w; struct packed {logic [3:0] h, l;} n;} u; u x; always_ff @(posedge clk) begin x.w <= a; if (b[0]) x.n.h <= b[7:4]; end
assign q = x; assign r = {x.n.l, x.n.h}; task automatic t(input logic [7:0] i, output logic [7:0] o, inout logic [7:0] z); o = i + z; z = z ^ i; endtask
always_comb begin automatic logic [7:0] k = b; t(a, s, k); s ^= k; end
endmodule
