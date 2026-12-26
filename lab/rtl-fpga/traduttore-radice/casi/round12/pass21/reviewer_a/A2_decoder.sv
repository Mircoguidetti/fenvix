module t(input clk, input [7:0] op, output logic [1:0] y, w);
  always_comb begin y = 0;
    unique if (op[1:0] == 2'b11) y = 1;
    else if (op[7:0] == 8'h13)   y = 2;
    else                         y = 3; end
  assign w = op[1:0] == 2'b11 ? 1 : 3;
endmodule
