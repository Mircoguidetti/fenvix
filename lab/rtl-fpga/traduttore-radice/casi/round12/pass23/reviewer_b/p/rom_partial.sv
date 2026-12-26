module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [6:0] sg; always_latch case(a[2:0]) 0:sg=7'h3f;1:sg=7'h06;2:sg=7'h5b;3:sg=7'h4f;4:sg=7'h66;5:sg=7'h6d; endcase logic [6:0] T[6]='{7'h3f,6,7'h5b,7'h4f,7'h66,7'h6d}; assign y=sg; logic [6:0] q; always_latch if (a[2:0]<6) q=T[a[2:0]]; assign r=q;

endmodule
