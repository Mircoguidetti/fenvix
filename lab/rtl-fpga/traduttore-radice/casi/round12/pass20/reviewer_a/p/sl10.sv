
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input x, input [7:0] v, output [3:0] r [2]); begin if (x) r[0] = v[3:0]; r[1] = v[7:4]; end endtask logic [3:0] h [2]; always @(posedge clk) begin tk(c, a, h); o <= {h[0], h[1]}; end logic [3:0] z; reg [7:0] y; always @(posedge clk) begin if (c) z = a[3:0]; y <= {z, a[7:4]}; end assign e = y;
endmodule
