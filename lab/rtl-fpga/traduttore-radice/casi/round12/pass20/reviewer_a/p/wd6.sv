
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [127:0] x; assign x = {w, w, w, w} / {120'b0, a | 8'd1}; assign o = x[31:0]; logic [135:0] r; logic [127:0] qv; always_comb begin r = 0; qv = {4{w}}; for (int i = 0; i < 128; i++) begin r = {r[134:0], qv[127]}; qv = qv << 1; if (r >= (a | 8'd1)) begin r = r - (a | 8'd1); qv[0] = 1; end end end assign e = qv[31:0];
endmodule
