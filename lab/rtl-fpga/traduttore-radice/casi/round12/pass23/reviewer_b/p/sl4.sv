module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0] m[4],n[4]; always_ff @(posedge clk) begin m[1:3]<=m[0:2]; m[0]<=a; end always_ff @(posedge clk) begin for(int k=1;k<4;k++) n[k]<=n[k-1]; n[0]<=a; end assign y={m[0],m[1],m[2],m[3]}; assign r={n[0],n[1],n[2],n[3]};

endmodule
