interface fi; logic [3:0] w; endinterface
module t(input clk, input [3:0] d, output logic [3:0] o, output logic [3:0] n); fi g(); logic [3:0] x; assign g.w = {x[1:0], x[3:2]}; always_ff @(posedge clk) begin x = d; n <= g.w; o <= x; end endmodule
