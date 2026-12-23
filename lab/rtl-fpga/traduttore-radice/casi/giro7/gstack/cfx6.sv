module cfx6(input logic clk, input logic [7:0] d, output logic [7:0] q, output logic zz);
  function automatic int f(input int n); logic [3:0] s; int k; if (n > 5) s = 3; k = s; return k + n; endfunction
  localparam A = f(4); localparam B = A + 0; for (genvar g = 0; g < 8; g++) begin : G if (g < B) assign q[g] = d[g]; else assign q[g] = ~d[g]; end
  always_ff @(posedge clk) zz <= ~zz;
endmodule
