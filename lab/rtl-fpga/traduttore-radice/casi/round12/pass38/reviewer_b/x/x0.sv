
module x0(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
typedef struct packed { logic [3:0] a; logic [3:0] b; } t; t [3:0] m; always_ff @(posedge clk) begin m[i].a <= a[3:0]; m[j].b <= b[3:0]; end assign q = {m[i].b, m[j].a}; assign r = m;
endmodule
