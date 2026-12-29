module sb(input c, input [3:0] d, output reg [3:0] o); always @(posedge c) o = d; endmodule
module sn(input c, input a, output reg o); initial o = 0; always @(posedge c) o <= !o ^ a; endmodule
module sl(input e, input [3:0] d, output reg [3:0] o); always @* if (e) o = d; endmodule
module t(input clk, input [3:0] d, input [1:0] a, b, output reg [3:0] q);
struct packed {logic [3:0] u; logic [3:0] w;} s; always @(posedge clk) s.w = d; always @(posedge clk) s.u <= a; wire [3:0] r = s.w;
reg en=0; always @(posedge clk) en <= !en;
always @* case (en) 1'b1: q = r + 1; endcase
endmodule
