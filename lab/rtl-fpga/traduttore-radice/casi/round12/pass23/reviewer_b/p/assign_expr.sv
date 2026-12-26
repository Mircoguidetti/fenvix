module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] t,u; always_comb begin t=0;u=0; if ((t=a)>b) u=t; y={t,u}; end assign r={a,a>b?a:8'd0};

endmodule
