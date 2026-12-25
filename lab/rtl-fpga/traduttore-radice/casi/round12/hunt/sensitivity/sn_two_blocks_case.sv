module sn_two_blocks_case(input logic clk, input logic [7:0] a, input logic s, output logic [7:0] y);
  logic [3:0][7:0] x;
  always_comb begin x[0] = a; case (x[1]) 1: x[2] = 5; 2, 3: x[2] = 9; default: x[2] = x[1] + 1; endcase end
  always_comb begin x[1] = x[0] + 1; unique if (x[2] == 9) x[3] = 7; else x[3] = x[2] + 1; end
  assign y = x[3];
endmodule
