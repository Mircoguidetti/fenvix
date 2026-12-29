interface I #(int W=4)(input logic clk); logic [W-1:0] d, q; always_ff @(posedge clk) q <= d; endinterface
module t(input clk, input [3:0] a, output logic [3:0] y); I #(4) i[1:0](.clk(clk)); assign i[0].d = a; assign i[1].d = i[0].q; assign y = i[1].q; endmodule
