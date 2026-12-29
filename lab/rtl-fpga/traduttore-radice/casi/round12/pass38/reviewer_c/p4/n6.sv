module n6(input logic clk, input logic [2:0] op, input logic [7:0] a, b, output logic [7:0] y, output logic [2:0] pr, output logic z);
  always_comb begin unique casez (op) 3'b1??: y = a; 3'b01?: y = b; 3'b001: y = a ^ b; 3'b000: y = '0; endcase end
  always_comb priority case (1'b1) a[0]: pr = 0; a[1]: pr = 1; a[2]: pr = 2; default: pr = 7; endcase
  always_comb unique if (op == 0) z = a[0]; else if (op == 1) z = b[0]; else z = 1'b0;
endmodule
