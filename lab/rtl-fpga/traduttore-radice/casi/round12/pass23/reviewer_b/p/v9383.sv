module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[4]; logic [1:0] k; always_ff @(posedge clk) begin for(int z=0;z<4;z++) begin m[z]<=m[(z+3)%4]+a[z]; end end logic [7:0] n[4]; always_ff @(posedge clk) begin n[0]<=n[3]+a[0];n[1]<=n[0]+a[1];n[2]<=n[1]+a[2];n[3]<=n[2]+a[3]; end assign y={m[0],m[1],m[2],m[3]}; assign r={n[0],n[1],n[2],n[3]};

endmodule
