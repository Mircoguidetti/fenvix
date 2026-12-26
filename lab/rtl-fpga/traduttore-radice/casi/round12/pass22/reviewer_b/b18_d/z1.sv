module t #(parameter int W=8, parameter string NAME="x")(input clk, rst_n, input [W-1:0] a, input v, output logic [W-1:0] q); 
if (W<2) $error("bad"); if (W>64) begin : g_bad $fatal(1,"no"); end initial begin assert (W>1) else $fatal(1,"%s",NAME); $display("hi %m %0d",W); end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) q<='0; else if (v) begin q<=a; $display("%t q=%h",$time,q); if (a==8'hff) $error("x"); end
a1: assert property (@(posedge clk) disable iff (!rst_n) v |=> q==$past(a)) else $error("e"); c1: cover property (@(posedge clk) v ##1 v); as2: assume property (@(posedge clk) !$isunknown(a)); final $display("end"); always_comb assert (q>=0); endmodule
