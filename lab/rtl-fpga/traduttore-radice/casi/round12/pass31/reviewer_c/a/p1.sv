module c1(input clk, input logic e = 1'b1, output logic q, r); initial q = e; always_ff @(posedge clk) r <= q; endmodule
module t(input clk, input a, output [7:0] y); logic z = 0; logic w; assign w = z; logic o = 1; 
always_ff @(posedge clk) z <= a;
c1 u0(clk, z, y[0], y[1]); c1 u1(clk, w, y[2], y[3]); c1 u2(clk, , y[4], y[5]); c1 u3(.clk, .e(1'b0), .q(y[6]), .r(y[7])); endmodule
