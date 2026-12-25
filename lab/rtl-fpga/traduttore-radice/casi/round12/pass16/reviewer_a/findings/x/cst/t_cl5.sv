module t_cl5(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x='1; always_ff @(posedge clk) o <= $countones(x); assign p = $countones(x); endmodule
