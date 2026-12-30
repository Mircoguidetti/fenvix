interface bus_if #(parameter int W=8)(input logic clk, input logic rst_n); logic [W-1:0] d; logic v, r; logic [3:0] cnt; // logic inside the interface
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) cnt <= '0; else if (v && r) cnt <= cnt + 1; assign r = cnt != 4'd9 || !v; task automatic nothing; endtask
 modport a(output d, v, input r, cnt); modport b(input d, v, r, clk, .c(cnt)); endinterface
module prod(bus_if.a x, input logic [7:0] i); assign x.d = i; assign x.v = i[0]; endmodule
module cons(bus_if.b x, output logic [7:0] o); always_ff @(posedge x.clk) if (x.v & x.r) o <= x.d + x.c; endmodule
module q01(input clk, rst_n, input [7:0] i, output [7:0] o); bus_if #(8) b(clk, rst_n); prod p(b.a, i); cons c(b, o); endmodule
