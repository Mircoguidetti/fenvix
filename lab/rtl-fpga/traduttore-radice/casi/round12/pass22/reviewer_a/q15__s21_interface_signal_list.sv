// s21 interface signal list
interface i_t; logic [7:0] x, y; endinterface
module sub(i_t p, output logic [7:0] g); always @(p.x) g = p.x ^ p.y; endmodule
module t(input [15:0] a, output logic [7:0] g); i_t i(); assign {i.x, i.y} = a; sub u(i, g); endmodule
