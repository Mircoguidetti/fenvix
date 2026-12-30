module o1(input clk, input [99:0] v, input [6:0] i, input [7:0] a, output logic [7:0] q, output [7:0] o, output p);
 always_ff @(posedge clk) q <= (v[i +: 8] + a) ^ q; assign o = i < 90 ? v[i +: 8] - a : a; assign p = v[i] & a[0];
endmodule
