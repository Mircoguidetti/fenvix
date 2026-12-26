package cfg_pkg;
  localparam logic [7:0] DIV [4] = '{8'd1, 8'd3, 8'd7, 8'd15};
  function automatic logic [7:0] div_of(input logic [7:0] mode); return DIV[mode[1:0]]; endfunction
endpackage
module t(input clk, input [7:0] a, output logic [7:0] q);
  localparam logic [7:0] D = cfg_pkg::div_of(8'h21);
  always_ff @(posedge clk) q <= a ^ D;
endmodule
