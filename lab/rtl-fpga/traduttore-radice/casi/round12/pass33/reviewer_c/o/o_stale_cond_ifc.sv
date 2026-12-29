interface fi; logic [3:0] w; endinterface
module t(input clk, input [3:0] d, output logic [3:0] o, output logic [3:0] n); fi g(); logic [3:0] x; assign g.w = x[0] ? x : 4'd3; always_ff @(posedge clk) begin x = d; n <= g.w; o <= x; end endmodule
