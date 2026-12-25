module t(input clk, input go, output logic [3:0] n);
 logic [3:0] cnt = 4'd3, nxt = 4'd9; always @(posedge clk) if (go) cnt <= nxt;
 always @* nxt = cnt + 1; assign n = nxt;
endmodule
