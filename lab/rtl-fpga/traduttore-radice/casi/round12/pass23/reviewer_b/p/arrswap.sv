module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[4],n[4]; always_ff @(posedge clk) begin {m[0],m[1],m[2],m[3]}<={m[1],m[2],m[3],a}; end always_ff @(posedge clk) begin n[3]<=a; for(int k=0;k<3;k++) n[k]<=n[k+1]; end assign y={m[0],m[1],m[2],m[3]}; assign r={n[0],n[1],n[2],n[3]};

endmodule
