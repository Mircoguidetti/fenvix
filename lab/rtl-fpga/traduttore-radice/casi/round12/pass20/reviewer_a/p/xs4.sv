
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic tk(input x, input [7:0] v, inout [7:0] r); if (x) r = v; endtask logic [7:0] h; always_ff @(posedge clk) begin tk(c, a, h); o <= h; end logic [7:0] z, y; always_ff @(posedge clk) begin if (c) z = a; y <= z; end assign e = y;
endmodule
