//T d_idx
module d_idx(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] q; assign q = 8'hA5; assign y = b[(a[2:0]/a[2:0])+:4]; assign z = q[a/a +: 3];
endmodule
