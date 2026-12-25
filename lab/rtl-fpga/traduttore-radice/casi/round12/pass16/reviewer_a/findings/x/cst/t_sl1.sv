module t_sl1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [6:0] x=7'h55; wire [5:0] y=9; always_ff @(posedge clk) o <= x[y]; assign p = x[y]; endmodule
