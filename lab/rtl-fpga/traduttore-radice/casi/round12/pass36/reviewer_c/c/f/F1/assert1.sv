module t(input logic clk, rst_n, input logic v, r, input logic [7:0] d, output logic [7:0] q);
 always_ff @(posedge clk) if (v && r) q <= d;
 property p; @(posedge clk) disable iff (!rst_n) v && !r |=> v && $stable(d); endproperty
 a_stable: assert property (p) else $error("x");
 c1: cover property (@(posedge clk) v ##1 r);
 a2: assume property (@(posedge clk) $onehot0({v,r}));
endmodule
