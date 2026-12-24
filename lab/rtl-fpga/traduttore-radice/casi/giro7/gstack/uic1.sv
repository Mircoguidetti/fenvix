module uic1(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  function automatic int sz(input int n); unique if (n > 4) return 8; else if (n > 2) return 4; else return 2; endfunction
  parameter N = 6; localparam int S = sz(N); assign q = d + S;
  always_ff @(posedge clk) zz <= ~zz;
endmodule
