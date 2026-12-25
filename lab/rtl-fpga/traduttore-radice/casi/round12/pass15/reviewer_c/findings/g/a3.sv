module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [1:0] q = 2; wire r = q[1] ^ q[0]; always_ff @(posedge clk) q <= a[1:0]; always_ff @(negedge r) o <= o + 1; assign o2 = 0;
endmodule
