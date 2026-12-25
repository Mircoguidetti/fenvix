// branch unit of a 64-bit processor: "less than" from the borrow of a 65-bit subtraction
module t(input clk, input rst_n, input [63:0] rs1, rs2, input [63:0] imm, input is_signed, invert, valid, output logic [63:0] pc);
  logic [63:0] a, b; logic sgn, inv, v;
  always_ff @(posedge clk) begin a <= rs1; b <= rs2; sgn <= is_signed; inv <= invert; v <= valid; end
  wire [64:0] diff = {sgn & a[63], a} - {sgn & b[63], b};
  wire taken = diff[64] ^ inv;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) pc <= 0; else if (v) pc <= taken ? imm : pc + 4;
endmodule
