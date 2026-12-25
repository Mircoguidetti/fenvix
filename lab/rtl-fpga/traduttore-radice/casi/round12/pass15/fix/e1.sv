module e1(input clk, input s, a, output logic o, output w, v);
supply1 k; supply0 [1:0] g;
assert property (@(posedge clk) s |-> ##1 !s);
always_ff @(posedge clk) o <= @(posedge clk) a;
pullup(v); bufif1(v, a, s);
endmodule
