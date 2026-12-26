module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[0:3]; logic [7:0] n[3:0]; always_comb begin m='{a,b,1,2}; n=m; y={n[3],n[2],n[1],n[0],n[0+:1][0]}; r={a,b,8'd1,8'd2,8'd2}; end

endmodule
