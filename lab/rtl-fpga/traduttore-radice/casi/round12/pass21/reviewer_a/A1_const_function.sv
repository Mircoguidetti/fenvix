// the period of a divider, taken from a small table by a function that only a localparam uses
module t(input clk, input [7:0] a, output logic [7:0] q);
  function automatic logic [7:0] period(input logic [7:0] mode);
    logic [7:0] tab [4];
    tab[0] = 8'd1; tab[1] = 8'd3; tab[2] = 8'd7; tab[3] = 8'd15;
    return tab[mode[1:0]];
  endfunction
  localparam logic [7:0] P = period(8'h21);
  always_ff @(posedge clk) q <= a ^ P;
endmodule
