module q(input logic clk, input logic [3:0] x, output logic [3:0] o0);
  logic [3:0] k = 4'd0;
  always_ff @(posedge clk) k <= x;
  assign o0 = k;
`ifdef VERILATOR
  export "DPI-C" function leggi_k;
  function int leggi_k(); return {28'd0, k}; endfunction
`endif
endmodule
