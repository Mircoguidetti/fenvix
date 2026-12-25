module t_sl3(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x='1; wire [7:0] y=2; always_ff @(posedge clk) o <= x[y-:8]; assign p = x[y-:8]; endmodule
