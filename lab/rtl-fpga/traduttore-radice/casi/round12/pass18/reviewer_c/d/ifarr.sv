interface b_if; logic [7:0] d; logic v; endinterface
module w(b_if b, input [7:0] a); assign b.d = a + 1; assign b.v = a[0]; endmodule
module t(input clk, input [31:0] a, output logic [7:0] o, output logic [3:0] v); b_if b[4](); genvar g; generate for (g=0;g<4;g++) begin : G w u(b[g], a[8*g +: 8]); assign v[g] = b[g].v; end endgenerate
 always_ff @(posedge clk) o <= b[0].d ^ b[3].d; endmodule
