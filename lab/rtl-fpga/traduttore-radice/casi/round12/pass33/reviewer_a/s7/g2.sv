module s(inout wire [3:0] p, input [3:0] d, input e); assign p = e ? d : 4'bz; endmodule
module t(input clk, input [3:0] a, b, input e, output logic [3:0] y); wire [3:0] w; s u(w, a, e); s v(w, b, ~e); always_ff @(posedge clk) y <= w; endmodule
