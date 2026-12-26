module c_fn_ag(input clk, input [7:0] a, output logic [7:0] y);
  typedef struct packed {logic a; logic [1:0] b;} S; localparam S Y = 3'bx10; 
  function automatic logic [7:0] h(input int u); if (Y.b == 2) return 8'd5; else return 8'd9; endfunction
  localparam logic [7:0] Q = h(1);
  always @(posedge clk) y <= a + Q;
endmodule
