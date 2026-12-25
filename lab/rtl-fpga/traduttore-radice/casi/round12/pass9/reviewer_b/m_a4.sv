package p; typedef enum logic [1:0] {A, B, C, D} e_t; typedef union packed { logic [15:0] raw; struct packed { e_t op; logic [5:0] imm; logic signed [7:0] off; } f; } ins_t;
  function automatic logic signed [15:0] ext(ins_t i); case (i.f.op) A: return 16'(i.f.off); B: return 16'(i.f.imm); C: return 16'(signed'(i.f.imm)); default: return i.raw; endcase endfunction
  localparam int T[4] = '{1, -3, 7, 100}; endpackage
module t import p::*; (input clk, input ins_t i, input [1:0] k, output logic signed [15:0] y, output logic [15:0] z, output e_t o);
  always_ff @(posedge clk) begin y <= ext(i) + 16'(T[k]); o <= e_t'(i.f.op + 2'd1); z <= {<<4{i.raw}}; end
endmodule
