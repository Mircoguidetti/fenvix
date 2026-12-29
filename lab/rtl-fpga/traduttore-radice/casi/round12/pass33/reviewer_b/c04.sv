module t(input clk, input rst, input [3:0] a, b, input push, pop, input signed [7:0] x, output logic signed [15:0] top, output logic [2:0] sp, output logic err, output logic [31:0] o);
  logic signed [15:0] stk [1:6]; logic signed [15:0] nn;
  task automatic alu(input logic [3:0] f, input logic signed [15:0] l, r, output logic signed [15:0] y, output logic bad); bad = 0; case (f) inside 0, 1: y = l + r; [2:3]: y = l - r; 4: y = l * r; 5: y = r == 0 ? 0 : l / r; 4'b011?: y = l >>> r[3:0]; [8:$]: begin y = {<<{l}}; bad = f == 15; end default: y = 0; endcase endtask
  logic bad; always_comb alu(a, stk[sp >= 2 ? sp - 1 : 1], top, nn, bad); assign top = stk[sp == 0 ? 1 : sp];
  always_ff @(posedge clk) if (rst) begin sp <= 0; err <= 0; end else priority case ({push, pop}) 2'b10: if (sp < 6) begin sp <= sp + 1; stk[sp + 1] <= x; end else err <= 1; 2'b01: if (sp > 0) sp <= sp - 1; else err <= 1; 2'b11: if (sp >= 2) begin stk[sp - 1] <= nn; sp <= sp - 1; err <= err | bad; end 2'b00: ; endcase
  assign o = {<<8{x, b, a, top}};
endmodule
