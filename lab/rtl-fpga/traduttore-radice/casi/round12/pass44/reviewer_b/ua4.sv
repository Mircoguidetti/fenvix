module ua4 #(parameter N=1)(input logic clk [N], input logic [7:0] d [N], output logic [7:0] q [N]);
 for (genvar i=0;i<N;i++) begin : g always_ff @(posedge clk[i]) q[i] <= d[i]; end
endmodule
