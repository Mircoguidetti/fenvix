module t(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
 logic [7:0] k; assign z = ~k;
 task automatic s(input int n, input logic [7:0] d); if (n < 8) begin k[n] = d[n] ^ d[0]; s(n+1, d); end endtask
 always @(posedge clk) begin s(0, a); y <= k; end
endmodule
