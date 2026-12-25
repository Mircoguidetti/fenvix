module t_cl6(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x=80'h1; always_ff @(posedge clk) o <= $onehot0(x); assign p = $onehot0(x); endmodule
