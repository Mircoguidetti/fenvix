//C clk=2
module jcase(input clk, input [3:0] op, input [15:0] a, b, output logic [16:0] y, output logic z, n, c, v); typedef enum logic [3:0] {ADD, SUB, AND_, OR_, XOR_, SLL, SRL, SRA, SLT, SLTU} op_e; op_e o; assign o = op_e'(op); logic [16:0] s;
 always_comb begin s = {1'b0, a} + {1'b0, (o == SUB || o == SLT) ? ~b : b} + 17'(o == SUB || o == SLT); y = 'x; unique case (o) ADD, SUB: y = s; AND_: y = a & b; OR_: y = a | b; XOR_: y = a ^ b; SLL: y = a << b[3:0]; SRL: y = a >> b[3:0]; SRA: y = $signed(a) >>> b[3:0]; SLT: y = {16'b0, s[15] ^ v}; SLTU: y = a < b; default: y = '0; endcase end
 assign z = ~|y[15:0], n = y[15], c = s[16], v = (a[15] == ((o == SUB || o == SLT) ? ~b[15] : b[15])) && (s[15] != a[15]); endmodule
