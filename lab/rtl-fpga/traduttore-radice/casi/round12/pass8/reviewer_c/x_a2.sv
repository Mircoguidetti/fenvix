module t(input clk, input [7:0] d, input e, output logic [7:0] y, output logic [7:0] n);
 logic [7:0] c; logic [7:0] w[2]; assign w[0] = c + 1; assign w[1] = w[0] ^ d; always @(posedge clk) begin if (e) c = d; else c = w[1]; case (w[0][1:0]) 0: y <= w[1]; 1: y <= w[0]; default: n <= n + w[1]; endcase end endmodule
