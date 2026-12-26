
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic tk(input x, input [7:0] v, output [7:0] r); r = 0; if (x) r = v; endtask logic [7:0] g; always_ff @(posedge clk) begin tk(c, a, g); o <= g; end logic [7:0] y; always_ff @(posedge clk) y <= c ? a : 0; assign e = y;
endmodule
