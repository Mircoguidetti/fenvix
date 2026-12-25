package sel_pkg;
  function automatic logic [3:0] nib(input logic [15:0] v, input logic [2:0] i);
    return v[i*4 +: 4];
  endfunction
endpackage
module pks(input logic clk, input logic [15:0] addr, input logic [2:0] i, input logic [15:0] v, output logic [3:0] q);
  always_ff @(posedge clk) if (addr == 16'hBEEF) q <= sel_pkg::nib(v, i);
endmodule
