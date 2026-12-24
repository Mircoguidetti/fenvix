module n1(input clk, input rst, input [3:0] op, input [7:0] x, z, output logic [7:0] y, output logic [3:0] c);
  function automatic [7:0] alu(input [3:0] op, input [7:0] x, z); alu = x + z; if (op[3]) begin if (op[0]) return x - z; end if (op[2]) alu = x & z; endfunction
  assign y = alu(op, x, z); always @(posedge clk or posedge rst) if (rst) c <= 0; else c <= c + 1;
endmodule
