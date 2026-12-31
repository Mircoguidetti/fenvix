module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic x; always @(d or e) x = ^d ^ ^e; assign q = {8{x}}; always @(a, b) r = a*b;
endmodule
