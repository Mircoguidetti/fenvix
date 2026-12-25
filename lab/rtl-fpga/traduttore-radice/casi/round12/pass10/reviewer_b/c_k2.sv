module k2(input clk, rst, input req, gnt, input [7:0] d, output logic [3:0] bad, output logic [7:0] ch, output logic s); // assertions with actions
 a1: assert property (@(posedge clk) disable iff (rst) req |=> gnt) else bad <= bad + 1; logic [1:0] c; always_ff @(posedge clk) begin assert (d != 8'd7) else ch <= ch + 1; c <= c + 1; end
 cover property (@(posedge clk) req && gnt); a2: assert property (@(posedge clk) $rose(req) |-> d[0]) else s <= ~s; always_comb begin assert final (c != 3 || 1); end endmodule
