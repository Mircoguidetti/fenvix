
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input [2:0] k, input v, output [7:0] r); r[k] = v; endtask logic [7:0] h; always @(posedge clk) begin tk(a[2:0], b[0], h); o <= h; end logic [7:0] z, y; always @(posedge clk) begin z[a[2:0]] = b[0]; y <= z; end assign e = y;
endmodule
