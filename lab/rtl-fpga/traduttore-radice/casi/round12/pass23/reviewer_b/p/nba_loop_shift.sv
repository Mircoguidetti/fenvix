module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[4], n[4];
always_ff @(posedge clk) begin m[0]<=a; for (int k=1;k<4;k++) m[k]<=m[k-1]; if (b[0]) foreach(m[k]) m[k]<=k; end
always_ff @(posedge clk) begin if (b[0]) begin n[0]<=0;n[1]<=1;n[2]<=2;n[3]<=3; end else begin n[0]<=a;n[1]<=n[0];n[2]<=n[1];n[3]<=n[2]; end end
assign y={m[0],m[1],m[2],m[3]}; assign r={n[0],n[1],n[2],n[3]};

endmodule
