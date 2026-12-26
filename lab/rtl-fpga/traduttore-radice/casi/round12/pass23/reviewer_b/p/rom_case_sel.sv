module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [6:0] sg; always_comb case(a[3:0]) 0:sg=7'h3f;1:sg=7'h06;2:sg=7'h5b;3:sg=7'h4f;4:sg=7'h66;5:sg=7'h6d;6:sg=7'h7d;7:sg=7'h07;8:sg=7'h7f;9:sg=7'h6f;default:sg=0; endcase logic [6:0] T[16]='{7'h3f,6,7'h5b,7'h4f,7'h66,7'h6d,7'h7d,7,7'h7f,7'h6f,0,0,0,0,0,0}; assign y=sg; assign r=T[a[3:0]];

endmodule
