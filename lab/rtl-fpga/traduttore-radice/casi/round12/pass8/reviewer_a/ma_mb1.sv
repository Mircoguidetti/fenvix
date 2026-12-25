module mb1(input clk, input [15:0] p, q, input [2:0] op, input [63:0] d, output logic [63:0] y);
 assign y = ({32'(p) * 32'(q), 32'(p)} & {32{op == 3'd2}}) ^ d;
endmodule
