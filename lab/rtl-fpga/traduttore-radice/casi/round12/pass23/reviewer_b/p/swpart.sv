module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [15:0] t; always_comb begin t={a,b}; {t[7:0],t[15:8]}=t; y=t; {t[3:0],t[15:4]}=t+1; y[31:16]=t; end wire [15:0] u={b,a}, v=u+1; assign r={v[11:0],v[15:12],u};

endmodule
