module s20(input clk, rst, input [7:0] d, output logic [7:0] q); // SVA & covergroup-free, final, immediate assert, $info
 always_ff @(posedge clk) if (rst) q <= 0; else q <= q + d; 
 property p; @(posedge clk) disable iff (rst) d == 0 |=> $stable(q); endproperty assert property (p) else $error("x"); assume property (@(posedge clk) d != 8'hff); always_comb assert (!$isunknown(d)) else $warning("u"); initial $info("hi"); final $display("bye"); endmodule
