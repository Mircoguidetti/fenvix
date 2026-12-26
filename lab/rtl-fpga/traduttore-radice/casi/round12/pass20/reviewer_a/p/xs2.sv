interface I(input clk); logic [7:0] r; task tk(input x, input [7:0] v, output [7:0] y); if (x) y = v; endtask task put(input x, input [7:0] v); logic [7:0] h; tk(x, v, h); r <= h; endtask endinterface
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
I i(clk); always_ff @(posedge clk) i.put(c, a); assign o = i.r; logic [7:0] z = 0; always_ff @(posedge clk) if (c) z <= a; assign e = z;
endmodule
