//C clk=2 rst
module c_q_e_0(input clk, rst, e, input [1:0] we, input [1:0][2:0] a, input [1:0][7:0] d, output logic [7:0] q, output logic [1:0][7:0] rq);
  logic [7:0] m [8];
  for (genvar g=0;g<2;g++) begin: w always @(posedge clk) if (we[g]) if (d[g][0]) m[a[g]] <= d[g]; else m[g] <= 8'(g); end
  always @(posedge clk) q <= m[a[1]];
  for (genvar g=0;g<2;g++) begin: rr always_ff @(posedge clk) rq[g] <= m[a[g]]; end
endmodule
