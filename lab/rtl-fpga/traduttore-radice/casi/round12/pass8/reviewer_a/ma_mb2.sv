module mb2(input clk, input [15:0] p, q, input [2:0] op, output logic [63:0] y);
 assign y = {32'(p) * 32'(q), {32{op == 3'd2}}};
endmodule
