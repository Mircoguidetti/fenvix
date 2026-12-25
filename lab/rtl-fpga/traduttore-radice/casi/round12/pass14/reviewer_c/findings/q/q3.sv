module q3(input clk, c, input [7:0] a, b, output [7:0] o); wire k = 1; logic e; initial e = k; wire e2 = e & c; logic [7:0] q = 0; always_ff @(posedge e2) q <= a; assign o = q; endmodule
