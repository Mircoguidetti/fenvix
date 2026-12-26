module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[2],n[2]; always_comb begin m='{a,b}; n='{b,8'(sa)}; y={m==n, m!=n}; r={a==b&&b==sa,!(a==b&&b==8'(sa))}; end

endmodule
