module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={w/{24'd0,a|8'd1},8'(b%(a|8'd1))}; logic [31:0] q; logic [31:0] rm; always_comb begin q=0; rm=0; for(int k=31;k>=0;k--) begin rm={rm[30:0],w[k]}; if(rm>=(a|1)) begin rm-=(a|1); q[k]=1; end end end assign r={q,8'(b-(b/(a|8'd1))*(a|8'd1))};

endmodule
