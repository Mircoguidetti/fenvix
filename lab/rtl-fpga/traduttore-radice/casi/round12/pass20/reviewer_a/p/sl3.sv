module u(input clk, input [1:0] k, output logic [7:0] y); function [7:0] cnt(input [1:0] k); reg [7:0] n; begin n = n + k; cnt = n; end endfunction always_ff @(posedge clk) y <= cnt(k); endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] x, y; u u1(clk, 2'd1, x); u u2(clk, 2'd2, y); assign o = x + y * 256; logic [7:0] z = 0, v = 0; always_ff @(posedge clk) begin z <= z + 1; v <= v + 2; end assign e = z + v * 256;
endmodule
