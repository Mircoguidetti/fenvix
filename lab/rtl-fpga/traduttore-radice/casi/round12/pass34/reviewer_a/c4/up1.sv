module leaf(output [3:0] y); assign y = t.cnt ^ mid.k; endmodule
module mid(output [3:0] y); logic [3:0] k; assign k = 4'd6; leaf l(.y); endmodule
module t(input clk, output [3:0] y); logic [3:0] cnt; always_ff @(posedge clk) cnt <= cnt + 1; mid m(.y); endmodule
