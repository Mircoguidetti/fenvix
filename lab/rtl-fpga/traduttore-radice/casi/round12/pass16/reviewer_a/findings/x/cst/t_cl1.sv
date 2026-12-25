module t_cl1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [31:0] x=0; always_ff @(posedge clk) o <= $clog2(x); assign p = $clog2(x); endmodule
