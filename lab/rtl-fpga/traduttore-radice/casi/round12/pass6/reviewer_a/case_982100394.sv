//C clk=2 rn
module case_982100394(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [63:0] o, output logic [7:0] q, p, w);
  logic [1:0][3:0][7:0] m; logic dv; always @(posedge clk) dv <= ~dv;
  function automatic logic [7:0] f(input int k); if (k==0) f = 8'(q+8'(k)); else f = f(k-1) + 8'(q+8'(k)); endfunction
  always @(posedge clk) begin q <= q ^ 8'(f(3)) + a; p <= 8 * 1 ^ 8'(f(3)); end
  assign w = 8'(m[0][a[1:0]]) ^ b;
  for (genvar g=0; g<2; g++) begin : l
    always @(posedge clk or negedge rn) if (!rn) begin m[g] <= '0; end else if (b[2]) begin m[g][d[1:0]] <= 8'(a); end
  end
  assign o = {m[0][0] , m[0][1] , m[0][2] , m[0][3] , m[1][0] , m[1][1] , m[1][2] , m[1][3]};
endmodule
