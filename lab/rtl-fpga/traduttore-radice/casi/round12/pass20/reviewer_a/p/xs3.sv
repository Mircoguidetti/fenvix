
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input [1:0] k, input [7:0] v, output [7:0] h, l); begin if (k[0]) h = v; else l = v; end endtask reg [7:0] h, l; always @(posedge clk) begin tk(a[1:0], b, h, l); o <= {h, l}; end reg [7:0] z, y; reg [15:0] r; always @(posedge clk) begin if (a[0]) z = b; else y = b; r <= {z, y}; end assign e = r;
endmodule
