module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef logic [7:0] arr[2]; function automatic arr sw(arr x); sw[0]=x[1]; sw[1]=x[0]; endfunction arr m,n; assign m='{a,b}; assign n=sw(m); assign y={n[0],n[1]}; assign r={b,a};

endmodule
