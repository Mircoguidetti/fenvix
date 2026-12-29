package cfg; typedef struct packed { int unsigned rows; int unsigned cols; logic [7:0] mask; } c_t; localparam c_t C = '{rows:3, cols:4, mask:8'hA5}; typedef enum logic [2:0] {ADD=1,SUB,MUL=5,NOP=0} op_e; endpackage
module p6 import cfg::*; #(parameter c_t P = C, parameter type DT = logic signed [P.cols*2-1:0])(input clk, input op_e op, input DT a, b, output DT y, output logic [P.rows-1:0][P.cols-1:0] g, output string_dummy);
assign string_dummy = op.name() == "MUL";
always_ff @(posedge clk) begin case (op) ADD: y <= a+b; SUB: y <= a-b; MUL: y <= DT'((a*b) >>> 2); default: y <= y; endcase g[P.rows-1] <= P.mask[P.cols-1:0]; for (int i=0;i<P.rows-1;i++) g[i] <= g[i+1] ^ a[P.cols-1:0]; end
endmodule
