module m5(input clk, input [7:0] a, b, output logic [7:0] q, output logic [7:0] r);
typedef struct packed {logic [3:0] h; logic [3:0] l;} t; t m[8]; t x = 8'h5a;
always @(posedge clk) begin m[a[2:0]].h <= b[3:0]; m[b[2:0]].l <= a[7:4]; x <= m[a[5:3]]; x.h <= x.l; end
assign q = x; assign r = m[x.l[2:0]];
endmodule
