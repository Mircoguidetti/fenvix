module sr #(parameter W=8)(input clk, input d, output logic [W-1:0] q); always_ff @(posedge clk) for (int i=0;i<W;i++) q[i] <= i==0 ? d : q[i-1]; endmodule
module t_d1(input clk, rst, req, ack, output logic s); always_ff @(posedge clk) s <= req & ~ack & ~rst; ap: assert property (@(posedge clk) disable iff (rst) $rose(req) |-> ##1 !s); endmodule
