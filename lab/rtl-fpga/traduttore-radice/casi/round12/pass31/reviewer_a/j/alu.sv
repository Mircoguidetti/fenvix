module alu(input clk, rst, input [31:0] a, b, input [2:0] op, input br, output logic [31:0] y, output logic zero, output logic [7:0] ntaken);
  always_comb case (op) 0: y = a + b; 1: y = a - b; 2: y = a & b; 3: y = a | b; 4: y = a ^ b; 5: y = $signed(a) < $signed(b); 6: y = a << b[4:0]; default: y = a >> b[4:0]; endcase
  assign zero = y == 0;
  always_ff @(posedge clk) if (rst) ntaken <= 0; else if (br && op == 1 && zero) ntaken <= ntaken + 8'd1;
endmodule
