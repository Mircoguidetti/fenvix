module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[2],n[2]; always_comb begin m='{a[1:0],b[1:0]}; n='{b[1:0],i}; y={m==n, m!=n}; r={a[1:0]==b[1:0]&&b[1:0]==i,!(a[1:0]==b[1:0]&&b[1:0]==i)}; end

endmodule
