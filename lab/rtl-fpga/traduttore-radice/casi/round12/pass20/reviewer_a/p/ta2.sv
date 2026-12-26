
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input x, input [7:0] v, output reg [7:0] r); if (x) r = v; endtask reg [7:0] g; always @(posedge clk) begin g = 8'h55; tk(c, a, g); o <= g; end logic [7:0] z, y; always_ff @(posedge clk) begin if (c) z = a; y <= z; end assign e = y;
endmodule
