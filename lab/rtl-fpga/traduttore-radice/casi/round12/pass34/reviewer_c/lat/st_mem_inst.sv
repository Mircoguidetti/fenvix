module sb(input c, input [3:0] d, output reg [3:0] o); always @(posedge c) o = d; endmodule
module sn(input c, input a, output reg o); initial o = 0; always @(posedge c) o <= !o ^ a; endmodule
module sl(input e, input [3:0] d, output reg [3:0] o); always @* if (e) o = d; endmodule
module t(input clk, input [3:0] d, input [1:0] a, b, output wire [3:0] q);
struct packed {logic [3:0] u; logic [3:0] w;} s; always @(posedge clk) s.w = d; always @(posedge clk) s.u <= a; wire [3:0] r = s.w;
reg em [0:3]; initial begin em[0]=0; em[1]=0; em[2]=0; em[3]=0; end always @(posedge clk) em[a] <= !em[a]; wire en = em[b];
sl i3(en, r, q);
endmodule
