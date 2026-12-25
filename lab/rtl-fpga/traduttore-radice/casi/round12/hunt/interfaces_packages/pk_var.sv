package pv; logic [3:0] cnt = 4'd3; endpackage
module pv1(input clk, input e); always_ff @(posedge clk) if (e) pv::cnt <= pv::cnt + 1; endmodule
module pk_var(input clk, input e, output [3:0] o); pv1 u(clk, e); assign o = pv::cnt; endmodule
