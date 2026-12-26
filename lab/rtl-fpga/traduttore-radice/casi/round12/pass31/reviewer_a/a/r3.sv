module t(input clk, input [15:0] a, output logic [15:0] y);
  typedef struct packed { logic [3:0] k; logic [11:0] v; } e_t; localparam e_t [2:0] TB = {16'h1234, 16'h5678, 16'h9abc};
  function automatic logic [11:0] look(input logic [3:0] k); look = 0; for (int i = 0; i < 3; i++) if (TB[i].k == k) look = TB[i].v; endfunction
  localparam logic [11:0] A = look(4'h5); assign y = a ^ A;
endmodule
