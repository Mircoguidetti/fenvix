module t(input clk, input [7:0] a, output logic [7:0] x, output logic [7:0] y);
 logic [7:0] k;
 task automatic s(input int n); if (n < 8) begin k = {k[6:0], k[7]^a[n]}; s(n+1); end endtask
 always @(posedge clk) begin k = x; s(0); x <= k; end
 assign y = ~x;
endmodule
