package cmd_pkg;
  typedef enum logic [1:0] {ADD = 0, SUB = 1, XOR = 2} op_e;
  function automatic logic [7:0] alu(input logic [1:0] op, input logic [7:0] a, b);
    unique case (op)
      ADD: alu = a + b;
      SUB: alu = a - b;
      XOR: alu = a ^ b;
    endcase
  endfunction
endpackage
module pkf(input logic clk, input logic [31:0] addr, input logic [1:0] op, input logic [7:0] a, b, output logic [7:0] q);
  always_ff @(posedge clk) if (addr == 32'h4000_0004) q <= cmd_pkg::alu(op, a, b);
endmodule
