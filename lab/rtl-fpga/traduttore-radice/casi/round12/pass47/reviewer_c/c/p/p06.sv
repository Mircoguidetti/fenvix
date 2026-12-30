module p06 (input logic clk, rst_n, input logic [31:0] ins, input logic v, output logic [31:0] r_o, output logic trap, output logic [31:0] pc);
  typedef enum logic [6:0] {OPI = 7'h13, OP = 7'h33, LUI = 7'h37, BR = 7'h63, JAL = 7'h6f} op_t; typedef struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; op_t op;} r_t; r_t i; assign i = r_t'(ins); logic [31:0] x [32]; logic [31:0] a, b, y; logic tk;
  wire signed [31:0] ii = {{20{ins[31]}}, ins[31:20]}; wire [31:0] bi = {{20{ins[31]}}, ins[7], ins[30:25], ins[11:8], 1'b0};
  always_comb begin a = i.rs1 == 0 ? '0 : x[i.rs1]; b = i.op == OPI ? ii : i.rs2 == 0 ? '0 : x[i.rs2]; tk = 0; y = 'x; trap = 0;
    case (i.op) OPI, OP: case (i.f3) 3'd0: y = (i.op == OP && i.f7[5]) ? a - b : a + b; 3'd1: y = a << b[4:0]; 3'd2: y = {31'b0, $signed(a) < $signed(b)}; 3'd3: y = {31'b0, a < b}; 3'd4: y = a ^ b; 3'd5: y = i.f7[5] ? $signed(a) >>> b[4:0] : a >> b[4:0]; 3'd6: y = a | b; 3'd7: y = a & b; endcase
     LUI: y = {ins[31:12], 12'b0}; JAL: y = pc + 4; BR: begin unique case (i.f3) 3'd0: tk = a == b; 3'd1: tk = a != b; 3'd4: tk = $signed(a) < $signed(b); 3'd5: tk = $signed(a) >= $signed(b); 3'd6: tk = a < b; 3'd7: tk = a >= b; default: trap = v; endcase y = '0; end default: begin trap = v; y = '0; end endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) pc <= 32'h80; else if (v) begin pc <= tk ? pc + bi : pc + 4; if (i.op != BR && i.rd != 0 && !trap) x[i.rd] <= y; end
  assign r_o = x[i.rd];
endmodule
